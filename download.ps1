
# ============================================
# First Setup Windows — загрузчик проекта
# Original author: PipidonDrakona
# ============================================

$ErrorActionPreference = "Stop"

$repoUrl = "https://github.com/PipidonDrakona/First-Setup-Windows/archive/refs/heads/main.zip"
$desktop = [Environment]::GetFolderPath("Desktop")
$destination = Join-Path $desktop "First Setup Windows"

# Не перезаписываем существующую папку
if (Test-Path $destination) {
    Write-Host "Папка уже существует: $destination" -ForegroundColor Yellow
    Write-Host "Удалите или переименуйте её перед повторной загрузкой."
    return
}

$tempRoot = Join-Path $env:TEMP ("FSW-" + [guid]::NewGuid().ToString("N"))
$zipPath = Join-Path $tempRoot "project.zip"

try {
    New-Item -ItemType Directory -Path $tempRoot | Out-Null

    Write-Host "Скачивание First Setup Windows..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $repoUrl -OutFile $zipPath -UseBasicParsing

    Write-Host "Распаковка архива..." -ForegroundColor Cyan
    Expand-Archive -LiteralPath $zipPath -DestinationPath $tempRoot -Force

    $source = Join-Path $tempRoot "First-Setup-Windows-main"

    if (-not (Test-Path (Join-Path $source "First_Setup_Windows.ps1"))) {
        throw "В архиве не найден основной скрипт проекта."
    }

    Move-Item -LiteralPath $source -Destination $destination

    Write-Host ""
    Write-Host "Загрузка успешно завершена!" -ForegroundColor Green
    Write-Host "Папка проекта: $destination" -ForegroundColor Green
    Write-Host "Основной скрипт автоматически не запускался." -ForegroundColor Yellow
}
catch {
    Write-Host "Ошибка загрузки: $_" -ForegroundColor Red
}
finally {
    if (Test-Path $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
