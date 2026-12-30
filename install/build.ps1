# Signs Herring.exe, then builds and signs the installer.
# Usage: .\build.ps1
#   You'll be prompted for the .pfx export password (input is hidden, never stored).

param(
    [string]$PfxPath = "C:\Users\carbon\certs\herring.pfx"
)

$ErrorActionPreference = "Stop"

$signtool = "C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\signtool.exe"
$iscc = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
$exePath = Join-Path $PSScriptRoot "..\bin\Release\Herring.exe"
$issPath = Join-Path $PSScriptRoot "herring.iss"

if (-not (Test-Path $PfxPath)) { throw "PFX not found at $PfxPath" }
if (-not (Test-Path $exePath)) { throw "Herring.exe not found at $exePath - build the app first" }

$securePassword = Read-Host "PFX export password" -AsSecureString
$plainPassword = [System.Net.NetworkCredential]::new("", $securePassword).Password

$signArgs = @(
    "sign", "/fd", "sha256",
    "/f", $PfxPath,
    "/p", $plainPassword,
    "/tr", "http://timestamp.digicert.com", "/td", "sha256"
)

Write-Host "Signing $exePath ..."
& $signtool @signArgs $exePath
if ($LASTEXITCODE -ne 0) { throw "Signing Herring.exe failed" }

Write-Host "Building and signing installer ..."
$signCommand = "`"$signtool`" sign /fd sha256 /f `"$PfxPath`" /p $plainPassword /tr http://timestamp.digicert.com /td sha256 `$f"
& $iscc "/Ssherringsign=$signCommand" $issPath
if ($LASTEXITCODE -ne 0) { throw "Building/signing installer failed" }

Write-Host "Done."
