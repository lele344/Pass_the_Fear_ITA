# Shared game-path detection for Pass The Fear Italian Tool.
# Dot-source from other scripts: . "$PSScriptRoot\Find-Game.ps1"

$script:PtfSteamAppId = "3561220"
$script:PtfGameExe = "PassTheFear.exe"

function Test-PtfGameRoot {
  param([string]$Path)
  if ([string]::IsNullOrWhiteSpace($Path)) { return $false }
  $exe = Join-Path $Path $script:PtfGameExe
  $data = Join-Path $Path "PassTheFear_Data"
  return (Test-Path $exe) -and (Test-Path $data)
}

function Get-PtfToolRoot {
  # Prefer caller-provided ToolRoot; else script that dot-sourced us.
  if ($script:PtfToolRoot) { return $script:PtfToolRoot }
  return $PSScriptRoot
}

function Read-PtfSavedGamePath {
  param([string]$ToolRoot)
  $cfg = Join-Path $ToolRoot "game_path.txt"
  if (-not (Test-Path $cfg)) { return $null }
  $raw = (Get-Content $cfg -Raw -Encoding UTF8).Trim().Trim('"')
  if (Test-PtfGameRoot $raw) { return (Resolve-Path $raw).Path }
  return $null
}

function Save-PtfGamePath {
  param([string]$ToolRoot, [string]$GameRoot)
  if (-not (Test-PtfGameRoot $GameRoot)) {
    throw "Cartella non valida (manca PassTheFear.exe): $GameRoot"
  }
  $cfg = Join-Path $ToolRoot "game_path.txt"
  Set-Content -Path $cfg -Value $GameRoot -Encoding UTF8
}

function Get-SteamInstallPath {
  $candidates = @(
    @{ Hive = 'HKCU'; Sub = 'Software\Valve\Steam'; Name = 'SteamPath' },
    @{ Hive = 'HKLM'; Sub = 'SOFTWARE\WOW6432Node\Valve\Steam'; Name = 'InstallPath' },
    @{ Hive = 'HKLM'; Sub = 'SOFTWARE\Valve\Steam'; Name = 'InstallPath' }
  )
  foreach ($c in $candidates) {
    try {
      $item = Get-ItemProperty -Path ("Registry::{0}\{1}" -f $c.Hive, $c.Sub) -ErrorAction Stop
      $val = $item.($c.Name)
      if ($val -and (Test-Path $val)) { return ($val -replace '/', '\') }
    } catch {}
  }
  foreach ($guess in @(
      "${env:ProgramFiles(x86)}\Steam",
      "$env:ProgramFiles\Steam"
    )) {
    if (Test-Path $guess) { return $guess }
  }
  return $null
}

function Get-SteamLibraryRoots {
  $roots = New-Object System.Collections.Generic.List[string]
  $steam = Get-SteamInstallPath
  if ($steam) { [void]$roots.Add($steam) }
  foreach ($extra in @("D:\SteamLibrary", "E:\SteamLibrary", "F:\SteamLibrary")) {
    if (Test-Path $extra) { [void]$roots.Add($extra) }
  }
  $all = New-Object System.Collections.Generic.List[string]
  foreach ($r in $roots) {
    [void]$all.Add((Resolve-Path $r).Path)
    $vdf = Join-Path $r "steamapps\libraryfolders.vdf"
    if (-not (Test-Path $vdf)) { continue }
    $text = Get-Content $vdf -Raw -ErrorAction SilentlyContinue
    if (-not $text) { continue }
    [regex]::Matches($text, '"path"\s+"([^"]+)"') | ForEach-Object {
      $p = $_.Groups[1].Value -replace '\\\\', '\'
      if (Test-Path $p) { [void]$all.Add((Resolve-Path $p).Path) }
    }
  }
  return $all | Select-Object -Unique
}

function Find-PtfGameViaSteam {
  foreach ($lib in Get-SteamLibraryRoots) {
    $apps = Join-Path $lib "steamapps"
    $manifest = Join-Path $apps "appmanifest_$($script:PtfSteamAppId).acf"
    if (Test-Path $manifest) {
      $text = Get-Content $manifest -Raw
      $m = [regex]::Match($text, '"installdir"\s+"([^"]+)"')
      if ($m.Success) {
        $cand = Join-Path $apps ("common\" + $m.Groups[1].Value)
        if (Test-PtfGameRoot $cand) { return (Resolve-Path $cand).Path }
      }
    }
    foreach ($name in @("Pass The Fear", "Pass the Fear", "PassTheFear")) {
      $cand = Join-Path $apps ("common\" + $name)
      if (Test-PtfGameRoot $cand) { return (Resolve-Path $cand).Path }
    }
  }
  return $null
}

function Resolve-PtfGameRoot {
  param(
    [string]$ToolRoot = $(Get-PtfToolRoot),
    [string]$Override,
    [switch]$Save
  )
  if ($Override -and (Test-PtfGameRoot $Override)) {
    $resolved = (Resolve-Path $Override).Path
    if ($Save) { Save-PtfGamePath -ToolRoot $ToolRoot -GameRoot $resolved }
    return $resolved
  }
  $saved = Read-PtfSavedGamePath -ToolRoot $ToolRoot
  if ($saved) { return $saved }

  $steam = Find-PtfGameViaSteam
  if ($steam) {
    if ($Save) { Save-PtfGamePath -ToolRoot $ToolRoot -GameRoot $steam }
    return $steam
  }

  # Sibling / parent heuristics (legacy)
  $parent = Split-Path $ToolRoot -Parent
  if (Test-PtfGameRoot $parent) {
    if ($Save) { Save-PtfGamePath -ToolRoot $ToolRoot -GameRoot $parent }
    return (Resolve-Path $parent).Path
  }
  $sibling = Join-Path $parent "Pass The Fear"
  if (Test-PtfGameRoot $sibling) {
    if ($Save) { Save-PtfGamePath -ToolRoot $ToolRoot -GameRoot $sibling }
    return (Resolve-Path $sibling).Path
  }

  throw @"
Pass The Fear non trovato automaticamente.
Imposta il percorso con:
  1) file game_path.txt nella cartella del tool, oppure
  2) .\Install-Mod.ps1 -GameRoot "D:\path\to\Pass The Fear"
Tool: $ToolRoot
"@
}
