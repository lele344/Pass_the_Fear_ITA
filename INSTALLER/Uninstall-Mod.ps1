#Requires -Version 5.1
<#
.SYNOPSIS
  Rimuove BepInEx / mod italiana dalla cartella del gioco.
  NON tocca la cartella del tool (traduzioni, sorgenti, cache).
#>
param(
  [string]$GameRoot,
  [switch]$Yes
)

$ErrorActionPreference = "Stop"
$ToolRoot = $PSScriptRoot
$script:PtfToolRoot = $ToolRoot
. (Join-Path $ToolRoot "Find-Game.ps1")

$GameRoot = Resolve-PtfGameRoot -ToolRoot $ToolRoot -Override $GameRoot

Write-Host "Tool root: $ToolRoot"
Write-Host "Game root: $GameRoot"
Write-Host ""
Write-Host "Verra rimosso dal GIOCO:"
Write-Host "  - winhttp.dll, doorstop_config.ini, .doorstop_version"
Write-Host "  - cartella BepInEx/"
Write-Host "La cartella del TOOL non viene toccata."
Write-Host ""

if (-not $Yes) {
  $ok = Read-Host "Confermi? (S/N)"
  if ($ok -notin @("S", "s")) { exit 0 }
}

foreach ($f in @("winhttp.dll", "doorstop_config.ini", ".doorstop_version")) {
  $p = Join-Path $GameRoot $f
  if (Test-Path $p) {
    Remove-Item -Force $p
    Write-Host "  Rimosso $f"
  }
}
$bep = Join-Path $GameRoot "BepInEx"
if (Test-Path $bep) {
  Remove-Item -Recurse -Force $bep
  Write-Host "  Rimossa cartella BepInEx"
}

Write-Host ""
Write-Host "Gioco pulito. Il tool e ancora in: $ToolRoot"
