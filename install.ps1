#Requires -Version 5.1
$ErrorActionPreference = "Stop"

$Name           = "Ocerna"
$Version        = "v1.0.0"
$RepoOwner      = "spkeaura-lang"
$RepoName       = "ocerna"
$ExpectedSha256 = "1B4FA6D04B2FC2D636A3146440E097425AABFA0499724A4FB55BD1AC6203638A"
$Url            = "https://github.com/$RepoOwner/$RepoName/releases/download/$Version/Ocerna.exe"

$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\$Name"
$DestExe    = Join-Path $InstallDir "$Name.exe"
$TempExe    = Join-Path $env:TEMP "$Name.exe"

Write-Host "Downloading $Name $Version..." -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Invoke-WebRequest -Uri $Url -OutFile $TempExe -UseBasicParsing

$ActualSha256 = (Get-FileHash -Path $TempExe -Algorithm SHA256).Hash
if ($ActualSha256 -ne $ExpectedSha256) {
    Remove-Item $TempExe -Force -ErrorAction SilentlyContinue
    throw "SHA-256 mismatch. Expected $ExpectedSha256, got $ActualSha256"
}

Move-Item -Path $TempExe -Destination $DestExe -Force

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$InstallDir*") {
    $NewPath = if ([string]::IsNullOrWhiteSpace($UserPath)) { $InstallDir } else { "$UserPath;$InstallDir" }
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    Write-Host "Added $InstallDir to User PATH. Restart your terminal to use '$Name'." -ForegroundColor Yellow
}

Write-Host "$Name installed to $DestExe" -ForegroundColor Green
