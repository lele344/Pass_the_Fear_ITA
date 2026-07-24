#Requires -Version 5.1
<#
.SYNOPSIS
  Installa BepInEx IL2CPP Bleeding Edge + mod italiana nel gioco rilevato.
  La cartella del TOOL resta separata; nel gioco finiscono solo i file BepInEx.
#>
param(
  [string]$GameRoot,
  [switch]$SkipDownload,
  [switch]$SkipBuild,
  [switch]$ForceItalian,
  [switch]$ForceBepInEx
)

$ErrorActionPreference = "Stop"
$ModRoot = $PSScriptRoot
$ToolRoot = Split-Path $ModRoot -Parent
$script:PtfToolRoot = $ToolRoot
. (Join-Path $ToolRoot "Find-Game.ps1")

$GameRoot = Resolve-PtfGameRoot -ToolRoot $ToolRoot -Override $GameRoot -Save

Write-Host "Tool root: $ToolRoot"
Write-Host "Game root: $GameRoot"

# Bleeding Edge required for metadata v31 (Unity 2022.3+).
$BepBuild = 785
$BepHash = "6abdba4"
$BepZipFile = "BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.$BepBuild+$BepHash.zip"
$BepZipUrl = "https://builds.bepinex.dev/projects/bepinex_be/$BepBuild/BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.$BepBuild%2B$BepHash.zip"
$CacheDir = Join-Path $ModRoot ".cache"
$ZipPath = Join-Path $CacheDir $BepZipFile
$MarkerPath = Join-Path $GameRoot "BepInEx\.ptf_bepinex_build"
New-Item -ItemType Directory -Force -Path $CacheDir | Out-Null

function Test-NeedsBepUpgrade {
  param([string]$Root, [int]$WantBuild, [string]$Marker)
  if ($ForceBepInEx) { return $true }
  if (-not (Test-Path (Join-Path $Root "doorstop_config.ini"))) { return $true }
  if (-not (Test-Path (Join-Path $Root "BepInEx"))) { return $true }
  if (-not (Test-Path $Marker)) { return $true }
  $have = (Get-Content $Marker -Raw -ErrorAction SilentlyContinue).Trim()
  return ($have -ne "$WantBuild")
}

function Clear-BepInteropCache {
  param([string]$Root)
  foreach ($rel in @("BepInEx\interop", "BepInEx\cache", "BepInEx\unity-libs")) {
    $p = Join-Path $Root $rel
    if (Test-Path $p) {
      Write-Host "  Pulisco $rel ..."
      Remove-Item -Recurse -Force $p
    }
  }
}

function Set-UnityLogListeningOff {
  param([string]$Root)
  $cfgDir = Join-Path $Root "BepInEx\config"
  New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
  $cfg = Join-Path $cfgDir "BepInEx.cfg"
  if (-not (Test-Path $cfg)) {
    @"
[Logging.Console]

Enabled = true

[Logging]

UnityLogListening = false
"@ | Set-Content -Path $cfg -Encoding UTF8
    Write-Host "  Creato BepInEx.cfg con UnityLogListening=false"
    return
  }
  $text = Get-Content $cfg -Raw
  if ($text -match '(?m)^\s*UnityLogListening\s*=') {
    $text = [regex]::Replace($text, '(?m)^\s*UnityLogListening\s*=\s*.*$', 'UnityLogListening = false')
  } elseif ($text -match '(?m)^\[Logging\]') {
    $text = [regex]::Replace($text, '(?m)^(\[Logging\]\s*)', "`$1`r`nUnityLogListening = false`r`n")
  } else {
    $text = $text.TrimEnd() + "`r`n`r`n[Logging]`r`nUnityLogListening = false`r`n"
  }
  Set-Content -Path $cfg -Value $text -Encoding UTF8
  Write-Host "  UnityLogListening=false in BepInEx.cfg"
}

if (-not $SkipDownload) {
  $needs = Test-NeedsBepUpgrade -Root $GameRoot -WantBuild $BepBuild -Marker $MarkerPath
  if ($needs) {
    Write-Host "[1/4] Scarico BepInEx 6.0.0-be.$BepBuild (metadata v31)..."
    if (-not (Test-Path $ZipPath)) {
      Invoke-WebRequest -Uri $BepZipUrl -OutFile $ZipPath -UseBasicParsing
    } else {
      Write-Host "  Uso zip in cache tool: $ZipPath"
    }
    Clear-BepInteropCache -Root $GameRoot
    Write-Host "[1/4] Estraggo BepInEx nella cartella del gioco..."
    Expand-Archive -Path $ZipPath -DestinationPath $GameRoot -Force
    Set-Content -Path $MarkerPath -Value "$BepBuild" -Encoding ASCII
  } else {
    Write-Host "[1/4] BepInEx be.$BepBuild gia presente."
    Clear-BepInteropCache -Root $GameRoot
  }
  Set-UnityLogListeningOff -Root $GameRoot
} else {
  Write-Host "[1/4] Skip download BepInEx."
}

$winhttp = Join-Path $GameRoot "winhttp.dll"
if (-not (Test-Path $winhttp)) {
  Write-Host "ATTENZIONE: winhttp.dll non trovato dopo l'estrazione."
}

Write-Host "[2/4] Sincronizzo dizionari Italian..."
$WorkspaceIt = Join-Path $ToolRoot "i18n_workspace\Italian"
$DstIt = Join-Path $ModRoot "Localization\Italian"
New-Item -ItemType Directory -Force -Path $DstIt | Out-Null
if (Test-Path $WorkspaceIt) {
  Copy-Item -Path (Join-Path $WorkspaceIt "*.xml") -Destination $DstIt -Force
  Write-Host "  Copiati XML da $WorkspaceIt"
} elseif (Test-Path (Join-Path $DstIt "*.xml")) {
  Write-Host "  Uso XML gia presenti in $DstIt"
} else {
  Write-Host "  Nessun XML italiano. Avvia prima Avvia_Traduzione_IT.bat"
}

$Project = Join-Path $ModRoot "PassTheFear.Italian\PassTheFear.Italian.csproj"
$DllCandidates = @(
  (Join-Path $ModRoot "PassTheFear.Italian\bin\Release\net6.0\PassTheFear.Italian.dll"),
  (Join-Path $ModRoot "PassTheFear.Italian\bin\Debug\net6.0\PassTheFear.Italian.dll")
)

if (-not $SkipBuild) {
  $dotnet = Get-Command dotnet -ErrorAction SilentlyContinue
  if ($dotnet) {
    Write-Host "[3/4] Compilo il plugin..."
    dotnet build $Project -c Release
    if ($LASTEXITCODE -ne 0) {
      Write-Host "Build fallita: provo DLL precompilata..."
    }
  } else {
    Write-Host "[3/4] .NET SDK assente: uso DLL precompilata nel tool."
  }
} else {
  Write-Host "[3/4] Skip build."
}

Write-Host "[4/4] Installo plugin in BepInEx/plugins..."
$Plugins = Join-Path $GameRoot "BepInEx\plugins\PassTheFear.Italian"
New-Item -ItemType Directory -Force -Path $Plugins | Out-Null

$Dll = $DllCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Dll) { throw "DLL plugin non trovata. Serve build o DLL in mod/PassTheFear.Italian/bin/Release/net6.0/" }

Copy-Item $Dll -Destination $Plugins -Force
Write-Host "  Plugin: $Dll"

$PluginLocDst = Join-Path $Plugins "Localization\Italian"
New-Item -ItemType Directory -Force -Path $PluginLocDst | Out-Null
if (Test-Path $DstIt) {
  Copy-Item (Join-Path $DstIt "*.xml") -Destination $PluginLocDst -Force -ErrorAction SilentlyContinue
}

if ($ForceItalian) {
  $cfgDir = Join-Path $GameRoot "BepInEx\config"
  New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
  $cfg = Join-Path $cfgDir "com.passthefear.italian.cfg"
  @"
[General]

## Abilita la mod italiana
# Setting type: Boolean
# Default value: true
Enabled = true

## Forza sempre l'italiano (anche senza selezionarlo nel menu)
# Setting type: Boolean
# Default value: false
ForceItalian = true

## Nome mostrato nel selettore lingua
# Setting type: String
# Default value: Italiano
LanguageDisplayName = Italiano
"@ | Set-Content -Path $cfg -Encoding UTF8
  Write-Host "  ForceItalian=true scritto in config."
}

Write-Host ""
Write-Host "=== INSTALLAZIONE COMPLETATA ==="
Write-Host "BepInEx: 6.0.0-be.$BepBuild"
Write-Host "Nel gioco sono stati aggiunti solo i file BepInEx (winhttp, doorstop, BepInEx/)."
Write-Host "Il tool resta in: $ToolRoot"
Write-Host "1) Avvia il gioco (prima volta: generazione interop)."
Write-Host "2) Impostazioni -> Lingua -> Italiano"
Write-Host "3) Log: BepInEx\LogOutput.log"
Write-Host "Disinstallazione: Disinstalla_Mod_IT.bat (pulisce solo il gioco)"
