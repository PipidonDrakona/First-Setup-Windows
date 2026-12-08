
$ErrorActionPreference = "Stop"

$repoUrl = "https://github.com/PipidonDrakona/First-Setup-Windows/archive/refs/heads/main.zip"
$desktop = [Environment]::GetFolderPath("Desktop")
$destination = Join-Path $desktop "First Setup Windows"

if (Test-Path $destination) {
    Write-Host "Folder already exists: $destination" -ForegroundColor Yellow
    Write-Host "Remove or rename it before downloading again."
    return
}

$tempRoot = Join-Path $env:TEMP ("FSW-" + [guid]::NewGuid().ToString("N"))
$zipPath = Join-Path $tempRoot "project.zip"

try {
    New-Item -ItemType Directory -Path $tempRoot | Out-Null

    Write-Host "Downloading First Setup Windows..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $repoUrl -OutFile $zipPath -UseBasicParsing

    Write-Host "Extracting archive..." -ForegroundColor Cyan
    Expand-Archive -LiteralPath $zipPath -DestinationPath $tempRoot -Force

    $source = Join-Path $tempRoot "First-Setup-Windows-main"

    if (-not (Test-Path (Join-Path $source "First_Setup_Windows.ps1"))) {
        throw "Main project script was not found in the archive."
    }

    Move-Item -LiteralPath $source -Destination $destination

    Write-Host ""
    Write-Host "Download completed successfully!" -ForegroundColor Green
    Write-Host "Project folder: $destination" -ForegroundColor Green
    Write-Host "The main setup script was NOT executed." -ForegroundColor Yellow
}
catch {
    Write-Host "Download error: $_" -ForegroundColor Red
}
finally {
    if (Test-Path $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
