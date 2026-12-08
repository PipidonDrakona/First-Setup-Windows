# ============================================
# First Setup Windows
# Безопасная начальная настройка Windows 11
#
# Версия: 2.2.2
# Original author: PipidonDrakona
# Автор: PipidonDrakona
# Дата: 2026.11.07
#
# License: GNU General Public License v3.0
# License URL: https://www.gnu.org/licenses/gpl-3.0.html
# Repository: https://github.com/PipidonDrakona/First-Setup-Windows
#
# Назначение: Установка компонентов, обновление ПО,
# удаление bloatware и телеметрии
# БЕЗ создания рисков для безопасности или стабильности системы.
#
# Примечание: Запускать от имени администратора.
# ============================================

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  Windows 11 Setup Script v2.2.2" -ForegroundColor Cyan
Write-Host "  Автор: PipidonDrakona" -ForegroundColor Gray
Write-Host "============================================`n" -ForegroundColor Cyan

# ============================================
# Загрузка конфигурации из programs_preset.json
# ============================================
Write-Host "`n>>> Загрузка конфигурации..." -ForegroundColor Cyan
$ConfigPath = Join-Path -Path (Split-Path -Parent $MyInvocation.MyCommand.Path) -ChildPath "programs_preset.json"

if (Test-Path $ConfigPath) {
    try {
        $Config = Get-Content -Path $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
        Write-Host "  ✓ Конфигурация загружена: $($Config.meta.preset_name)" -ForegroundColor Green
    } catch {
        Write-Host "  ✗ Ошибка парсинга programs_preset.json" -ForegroundColor Red
        Write-Host "  ℹ Проверьте синтаксис на https://jsonlint.com" -ForegroundColor DarkGray
        exit 1
    }
} else {
    Write-Host "  ✗ programs_preset.json не найден" -ForegroundColor Red
    Write-Host "  ℹ Создайте из шаблона в папке Presets" -ForegroundColor DarkGray
    exit 1
}

# ============================================
# Конвертация JSON в форматы, понятные скрипту
# ============================================
$WingetApps = @()
if ($Config.winget_apps) {
    foreach ($app in $Config.winget_apps) {
        $appObj = @{
            Name = $app.name
            Id = $app.id
        }
        if ($app.version) { $appObj.Version = $app.version }
        if ($app.exactMatch) { $appObj.exactMatch = $app.exactMatch }
        $WingetApps += $appObj
    }
}
$StoreApps = @()
if ($Config.store_apps) {
    foreach ($app in $Config.store_apps) {
        $StoreApps += @{
            Name = $app.name
            Id = $app.id
            Source = "msstore"
        }
    }
}
# Проверка прав администратора
$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $IsAdmin) {
    Write-Host "`n✗ ОШИБКА: Запустите скрипт от имени администратора!" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Запущен от имени администратора`n" -ForegroundColor Green

# ============================================
# Этап 0: Точка восстановления
# ============================================
Write-Host "`n>>> Этап 0: Создание точки восстановления системы" -ForegroundColor Cyan

try {
    Enable-ComputerRestore -Drive "$env:SystemDrive" -ErrorAction SilentlyContinue
    $restoreDescription = "Before Windows 11 Setup Script v2.2.2 - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    Checkpoint-Computer -Description $restoreDescription -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
    Write-Host "  ✓ Точка восстановления создана: '$restoreDescription'" -ForegroundColor Green
} catch {
    Write-Host "  ⚠ Не удалось создать точку восстановления (скрипт продолжит работу)" -ForegroundColor Yellow
    Write-Host "  ℹ Можно создать вручную: Система → Защита системы → Создать" -ForegroundColor DarkGray
}

# ============================================
# Этап 1: Активация Windows
# ============================================
Write-Host "`n>>> Этап 1: Активация Windows" -ForegroundColor Cyan
Write-Host "  ⚠ ВНИМАНИЕ: Сейчас откроется меню MAS-активации." -ForegroundColor Yellow
Write-Host "  ⚠ Выберите метод (обычно 1 - HWID для постоянной активации)." -ForegroundColor Yellow
Write-Host "  ⚠ Следуйте инструкциям в окне MAS, затем вернитесь к скрипту." -ForegroundColor Yellow
Write-Host ""
Read-Host "  Нажмите Enter, когда будете готовы продолжить"

try {
    Write-Host "  → Загрузка скрипта активации..." -ForegroundColor White
    Invoke-RestMethod https://get.activated.win | Invoke-Expression -ErrorAction Stop
    Write-Host "  ✓ Windows успешно активирована" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Ошибка активации Windows" -ForegroundColor Red
}

# ============================================
# Этап 2: Проверка WinGet
# ============================================
Write-Host "`n>>> Этап 2: Проверка доступности WinGet" -ForegroundColor Cyan
if (Get-Command winget -ErrorAction SilentlyContinue) {
    Write-Host "  ✓ winget доступен (встроен в Windows 11)" -ForegroundColor Green
} else {
    Write-Host "  ✗ winget не найден в системе" -ForegroundColor Red
    Write-Host "`n✗ КРИТИЧНО: winget недоступен. Скрипт завершает работу." -ForegroundColor Red
    exit 1
}

# ============================================
# Этап 3: Win11Debloat
# ============================================
Write-Host "`n>>> Этап 3: Запуск Win11Debloat" -ForegroundColor Cyan
Write-Host "  ⚠ Сейчас откроются окна Win11Debloat с выбором опций." -ForegroundColor Yellow
Write-Host "  ⚠ Проходите их вручную, читая описание каждой опции." -ForegroundColor Yellow
Write-Host "  ⚠ Справка: https://github.com/Raphire/Win11Debloat" -ForegroundColor DarkGray
Write-Host ""

try {
    Write-Host "  → Загрузка скрипта Win11Debloat..." -ForegroundColor White
    $debloatScript = Invoke-RestMethod "https://debloat.raphi.re/" -ErrorAction Stop
    Write-Host "  ✓ Скрипт загружен" -ForegroundColor Green

    # Сохраняем во временный файл — изолируем 'exit' внутри дочернего процесса
    $tempDebloat = "$env:TEMP\Win11Debloat_Temp.ps1"
    $debloatScript | Out-File -FilePath $tempDebloat -Encoding UTF8 -Force

    Write-Host "  → Запуск Win11Debloat..." -ForegroundColor White
    $process = Start-Process -FilePath "powershell.exe" `
        -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$tempDebloat`"" `
        -Wait -PassThru

    if (Test-Path $tempDebloat) { Remove-Item $tempDebloat -Force -ErrorAction SilentlyContinue }

    if ($process.ExitCode -eq 0) {
        Write-Host "  ✓ Win11Debloat завершён успешно" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ Win11Debloat завершён с кодом $($process.ExitCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ✗ Ошибка запуска Win11Debloat" -ForegroundColor Red
}

# ============================================
# Этап 4: Обновление через winget
# ============================================
Write-Host "`n>>> Этап 4: Обновление приложений через winget" -ForegroundColor Cyan
Write-Host "  → Проверка и установка обновлений..." -ForegroundColor White

try {
    winget upgrade --all --accept-source-agreements --accept-package-agreements
    Write-Host "  ✓ Обновление через winget завершено" -ForegroundColor Green
} catch {
    Write-Host "  ⚠ winget upgrade завершён с предупреждениями" -ForegroundColor Yellow
}

# ============================================
# Этап 5: Системные зависимости
# ============================================
Write-Host "`n>>> Этап 5: Установка системных зависимостей" -ForegroundColor Cyan

$Packages = @(
    @{ id = "Microsoft.VCRedist.2015+.x64"; name = "Visual C++ Redistributable x64" }
    @{ id = "Microsoft.VCRedist.2015+.x86"; name = "Visual C++ Redistributable x86" }
    @{ id = "Microsoft.DotNet.DesktopRuntime.8"; name = ".NET Desktop Runtime 8" }
    @{ id = "Microsoft.DotNet.DesktopRuntime.10"; name = ".NET Desktop Runtime 10" }
    @{ id = "Microsoft.DirectX"; name = "DirectX End-User Runtime" }
)

foreach ($pkg in $Packages) {
    Write-Host "`n  → Установка $($pkg.name)..." -ForegroundColor White
    $wingetArgs = @("install", "--id", $pkg.id, "--accept-source-agreements", "--accept-package-agreements")

    if ($pkg.PSObject.Properties.Name -contains "version") {
        $wingetArgs += "--version"
        $wingetArgs += $pkg.version
    }

    try {
        & winget @wingetArgs
        Write-Host "  ✓ $($pkg.name) установлен успешно" -ForegroundColor Green
    } catch {
        Write-Host "  ✗ Ошибка установки $($pkg.name)" -ForegroundColor Red
    }
}

# ============================================
# Этап 6: Установка UniGetUI
# ============================================
Write-Host "`n>>> Этап 6: Установка UniGetUI" -ForegroundColor Cyan
Write-Host "  → Установка UniGetUI..." -ForegroundColor White
try {
    winget install --exact --id "Devolutions.UniGetUI" --source winget --accept-source-agreements --accept-package-agreements

    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ UniGetUI установлен успешно" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ UniGetUI завершён с кодом $LASTEXITCODE" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ⚠ Не удалось установить UniGetUI" -ForegroundColor Yellow
}

# ============================================
# Этап 7: Приложения через winget
# ============================================
Write-Host "`n>>> Этап 7: Установка приложений через winget" -ForegroundColor Cyan

if ($WingetApps.Count -gt 0) {
    Write-Host "`n============================================" -ForegroundColor Cyan
    Write-Host "  Приложения winget (всего: $($WingetApps.Count))" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""

    for ($i = 0; $i -lt $WingetApps.Count; $i++) {
        $num = $i + 1
        Write-Host "  [$num] $($WingetApps[$i].Name)" -ForegroundColor White
    }
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Установить ВСЕ приложения через winget?" -ForegroundColor Yellow
    Write-Host "  [Enter] = Да (установить все)" -ForegroundColor Green
    Write-Host "  [N]     = Нет (пропустить все)" -ForegroundColor Red
    Write-Host "  [I]     = Индивидуальный выбор" -ForegroundColor Cyan
    Write-Host ""
    $installChoiceWinget = Read-Host "  Нажмите Enter, N или I"

    $choiceWinget = $installChoiceWinget.Trim().ToUpper()
    $wingetActionDone = $false

    if ([string]::IsNullOrWhiteSpace($choiceWinget)) {
        # Двойное подтверждение
        Write-Host "`n  ⚠ ВНИМАНИЕ: Будет установлено $($WingetApps.Count) приложений без дополнительных запросов!" -ForegroundColor Yellow
        $confirm = Read-Host "  Подтвердите (Enter=Продолжить / N=Отмена)"
        if ($confirm -eq 'N' -or $confirm -eq 'NO') {
            Write-Host "  → Установка отменена, переход к следующему этапу`n" -ForegroundColor DarkGray
            $choiceWinget = 'N'
            $wingetActionDone = $true
        } else {
            Write-Host "`n>>> Установка ВСЕХ приложений winget...`n" -ForegroundColor Green

            foreach ($app in $WingetApps) {
                Write-Host "`n  → Установка $($app.Name)..." -ForegroundColor Cyan

                try {
                    $wingetArgs = @("install", "--accept-source-agreements", "--accept-package-agreements")
                    if ($app.exactMatch) {
                        $wingetArgs += "-e"
                    }
                    $wingetArgs += "--id"
                    $wingetArgs += $app.Id
                    if ($app.Version) {
                        $wingetArgs += "--version"
                        $wingetArgs += $app.Version
                    }
                    winget @wingetArgs

                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "  ✓ $($app.Name) установлен успешно" -ForegroundColor Green
                    } else {
                        Write-Host "  ✗ Ошибка установки $($app.Name)" -ForegroundColor Red
                    }
                } catch {
                    Write-Host "  ✗ Ошибка при установке $($app.Name)" -ForegroundColor Red
                }
            }
            Write-Host "`n  ✓ Установка приложений winget завершена`n" -ForegroundColor Green
            $wingetActionDone = $true
        }
    }
    elseif ($choiceWinget -eq 'I') {
        Write-Host "`n>>> Выбор приложений winget для установки:`n" -ForegroundColor Cyan

        $wingetAppsToInstall = @()

        foreach ($app in $WingetApps) {
            Write-Host "  Установить $($app.Name)?" -ForegroundColor White -NoNewline
            Write-Host " [Enter=Да/N=Нет]" -ForegroundColor Gray -NoNewline
            Write-Host ": " -NoNewline
            $response = Read-Host " "

            if ([string]::IsNullOrWhiteSpace($response) -or $response.ToUpper() -eq 'Y' -or $response.ToUpper() -eq 'YES') {
                $wingetAppsToInstall += $app
                Write-Host "  → Будет установлен`n" -ForegroundColor Green
            } else {
                Write-Host "  → Пропущено`n" -ForegroundColor DarkGray
            }
        }

        Write-Host "`n============================================" -ForegroundColor Cyan
        Write-Host "  Итоги выбора" -ForegroundColor Cyan
        Write-Host "============================================" -ForegroundColor Cyan
        Write-Host "  Будет установлено: $($wingetAppsToInstall.Count)" -ForegroundColor Green
        Write-Host "  Пропущено:         $($WingetApps.Count - $wingetAppsToInstall.Count)" -ForegroundColor DarkGray
        Write-Host "============================================`n" -ForegroundColor Cyan

        if ($wingetAppsToInstall.Count -gt 0) {
            Write-Host "`n>>> Установка выбранных приложений winget...`n" -ForegroundColor Green

            foreach ($app in $wingetAppsToInstall) {
                Write-Host "`n  → Установка $($app.Name)..." -ForegroundColor Cyan
                try {
                    $wingetArgs = @("install", "--accept-source-agreements", "--accept-package-agreements")
                    if ($app.exactMatch) {
                        $wingetArgs += "-e"
                    }
                    $wingetArgs += "--id"
                    $wingetArgs += $app.Id
                    if ($app.Version) {
                        $wingetArgs += "--version"
                        $wingetArgs += $app.Version
                    }
                    winget @wingetArgs

                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "  ✓ $($app.Name) установлен успешно" -ForegroundColor Green
                    } else {
                        Write-Host "  ✗ Ошибка установки $($app.Name)" -ForegroundColor Red
                    }
                } catch {
                    Write-Host "  ✗ Ошибка при установке $($app.Name)" -ForegroundColor Red
                }
            }
            Write-Host "`n============================================" -ForegroundColor Cyan
            Write-Host "  Установка winget завершена!" -ForegroundColor Green
            Write-Host "============================================`n" -ForegroundColor Cyan
        } else {
            Write-Host "`n>>> Приложения winget не выбраны`n" -ForegroundColor DarkGray
        }
        $wingetActionDone = $true
    }
    elseif ($choiceWinget -eq 'N') {
    Write-Host "`n>>> Пропуск ВСЕХ приложений winget`n" -ForegroundColor Red
    $wingetActionDone = $true
    }

    if (-not $wingetActionDone) {
        Write-Host "`n  ✗ Неверный выбор. Пропуск приложений winget.`n" -ForegroundColor Red
    }
} else {
    Write-Host "  ℹ В конфиге нет приложений winget для установки`n" -ForegroundColor Cyan
}

# ============================================
# Этап 8: Приложения из Microsoft Store
# ============================================
Write-Host "`n>>> Этап 8: Приложения из Microsoft Store" -ForegroundColor Cyan

if ($StoreApps.Count -gt 0) {
    Write-Host "`n============================================" -ForegroundColor Cyan
    Write-Host "  Приложения Microsoft Store (всего: $($StoreApps.Count))" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""

    for ($i = 0; $i -lt $StoreApps.Count; $i++) {
        $num = $i + 1
        Write-Host "  [$num] $($StoreApps[$i].Name)" -ForegroundColor White
    }

    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Установить ВСЕ приложения из Microsoft Store?" -ForegroundColor Yellow
    Write-Host "  [Enter] = Да (установить все)" -ForegroundColor Green
    Write-Host "  [N]     = Нет (пропустить все)" -ForegroundColor Red
    Write-Host "  [I]     = Индивидуальный выбор" -ForegroundColor Cyan
    Write-Host ""
    $installChoiceStore = Read-Host "  Нажмите Enter, N или I"

    $choiceStore = $installChoiceStore.Trim().ToUpper()
    $storeActionDone = $false

    if ([string]::IsNullOrWhiteSpace($choiceStore)) {
        # Двойное подтверждение
        Write-Host "`n  ⚠ ВНИМАНИЕ: Будет установлено $($StoreApps.Count) приложений без дополнительных запросов!" -ForegroundColor Yellow
        $confirm = Read-Host "  Подтвердите (Enter=Продолжить / N=Отмена)"
        if ($confirm -eq 'N' -or $confirm -eq 'NO') {
            Write-Host "  → Установка отменена, переход к следующему этапу`n" -ForegroundColor DarkGray
            $choiceStore = 'N'
            $storeActionDone = $true
        } else {
            Write-Host "`n>>> Установка ВСЕХ приложений Microsoft Store...`n" -ForegroundColor Green

            foreach ($app in $StoreApps) {
                Write-Host "`n  → Установка $($app.Name)..." -ForegroundColor Cyan

                try {
                    if ($app.Source -eq "msstore") {
                        winget install --id "$($app.Id)" --source msstore --accept-source-agreements --accept-package-agreements
                    } else {
                        winget install --id "$($app.Id)" --accept-source-agreements --accept-package-agreements
                    }

                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "  ✓ $($app.Name) установлен успешно" -ForegroundColor Green
                    } else {
                        Write-Host "  ✗ Ошибка установки $($app.Name)" -ForegroundColor Red
                    }
                } catch {
                    Write-Host "  ✗ Ошибка при установке $($app.Name)" -ForegroundColor Red
                }
            }
            Write-Host "`n  ✓ Установка Microsoft Store завершена`n" -ForegroundColor Green
            $storeActionDone = $true
        }
    }
    elseif ($choiceStore -eq 'I') {
        Write-Host "`n>>> Выбор приложений Microsoft Store для установки:`n" -ForegroundColor Cyan

        $storeAppsToInstall = @()

        foreach ($app in $StoreApps) {
            Write-Host "  Установить $($app.Name)?" -ForegroundColor White -NoNewline
            Write-Host " [Enter=Да/N=Нет]" -ForegroundColor Gray -NoNewline
            Write-Host ": " -NoNewline
            $response = Read-Host " "

            if ([string]::IsNullOrWhiteSpace($response) -or $response.ToUpper() -eq 'Y' -or $response.ToUpper() -eq 'YES') {
                $storeAppsToInstall += $app
                Write-Host "  → Будет установлен`n" -ForegroundColor Green
            } else {
                Write-Host "  → Пропущено`n" -ForegroundColor DarkGray
            }
        }

        Write-Host "`n============================================" -ForegroundColor Cyan
        Write-Host "  Итоги выбора" -ForegroundColor Cyan
        Write-Host "============================================" -ForegroundColor Cyan
        Write-Host "  Будет установлено: $($storeAppsToInstall.Count)" -ForegroundColor Green
        Write-Host "  Пропущено:         $($StoreApps.Count - $storeAppsToInstall.Count)" -ForegroundColor DarkGray
        Write-Host "============================================`n" -ForegroundColor Cyan

        if ($storeAppsToInstall.Count -gt 0) {
            Write-Host "`n>>> Установка выбранных приложений Microsoft Store...`n" -ForegroundColor Green

            foreach ($app in $storeAppsToInstall) {
                Write-Host "`n  → Установка $($app.Name)..." -ForegroundColor Cyan

                try {
                    if ($app.Source -eq "msstore") {
                        winget install --id "$($app.Id)" --source msstore --accept-source-agreements --accept-package-agreements
                    } else {
                        winget install --id "$($app.Id)" --accept-source-agreements --accept-package-agreements
                    }

                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "  ✓ $($app.Name) установлен успешно" -ForegroundColor Green
                    } else {
                        Write-Host "  ✗ Ошибка установки $($app.Name)" -ForegroundColor Red
                    }
                } catch {
                    Write-Host "  ✗ Ошибка при установке $($app.Name)" -ForegroundColor Red
                }
            }

            Write-Host "`n============================================" -ForegroundColor Cyan
            Write-Host "  Установка Microsoft Store завершена!" -ForegroundColor Green
            Write-Host "============================================`n" -ForegroundColor Cyan
        } else {
            Write-Host "`n>>> Приложения Microsoft Store не выбраны`n" -ForegroundColor DarkGray
        }
        $storeActionDone = $true
    }
    elseif ($choiceStore -eq 'N') {
    Write-Host "`n>>> Пропуск ВСЕХ приложений Microsoft Store`n" -ForegroundColor Red
    $storeActionDone = $true
    }

    if (-not $storeActionDone) {
        Write-Host "`n  ✗ Неверный выбор. Пропуск приложений Microsoft Store.`n" -ForegroundColor Red
    }
} else {
    Write-Host "  ℹ В конфиге нет приложений Store для установки`n" -ForegroundColor Cyan
}

# ============================================
# Этап 9: Финальное обновление
# ============================================
Write-Host "`n>>> Этап 9: Финальное обновление всех пакетов" -ForegroundColor Cyan
Write-Host "`n  → Обновление пакетов winget..." -ForegroundColor Cyan
try {
    winget upgrade --all --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Пакеты winget обновлены успешно" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ winget обновление завершено с предупреждениями" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ✗ Ошибка обновления пакетов winget" -ForegroundColor Red
}

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  Финальное обновление завершено" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

# ============================================
# Этап 10: Очистка временных файлов
# ============================================
Write-Host "`n>>> Этап 10: Очистка временных файлов" -ForegroundColor Cyan

$tempPaths = @(
    "$env:TEMP\winget",
    "$env:TEMP\Win11Debloat",
    "$env:TEMP\Win11Debloat_Temp.ps1",
    "$env:TEMP\activated.win"
)

$cleanedCount = 0

foreach ($path in $tempPaths) {
    if (Test-Path $path) {
        try {
            Remove-Item -Path $path -Recurse -Force -ErrorAction Stop
            Write-Host "  ✓ Очищено: $path" -ForegroundColor Green
            $cleanedCount++
        } catch {
            Write-Host "  ⚠ Не удалось очистить: $path" -ForegroundColor Yellow
        }
    }
}

if ($cleanedCount -eq 0) {
    Write-Host "  ℹ Временные файлы не найдены" -ForegroundColor Cyan
} else {
    Write-Host "  ✓ Очищено путей: $cleanedCount" -ForegroundColor Green
}

# ============================================
# Завершение и запрос перезагрузки
# ============================================

Write-Host "`n============================================" -ForegroundColor Green
Write-Host "  ✓ Настройка завершена!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green

# После такой большой настройки перезагрузка рекомендуется всегда
$RebootRecommended = $true

Write-Host "`n⚠ Перезагрузка рекомендуется для применения всех изменений." -ForegroundColor Yellow
Write-Host ""
Write-Host "Вы хотите перезагрузить систему сейчас?" -ForegroundColor Yellow
Write-Host "  [Y] = Да, перезагрузить сейчас" -ForegroundColor Green
Write-Host "  [N] = Нет, выйти без перезагрузки" -ForegroundColor Gray
Write-Host ""
$rebootChoice = Read-Host "  Нажмите Y или N"

if ($rebootChoice.Trim().ToUpper() -eq 'Y' -or $rebootChoice.Trim().ToUpper() -eq 'YES') {
    Write-Host "`n>>> Перезагрузка системы через 5 секунд..." -ForegroundColor Cyan
    Start-Sleep -Seconds 5
    Restart-Computer -Force
} else {
    Write-Host "`n>>> Выход без перезагрузки." -ForegroundColor Cyan
    Write-Host "`nНастройка Windows 11 завершена." -ForegroundColor Green
    Write-Host "Нажмите Enter для выхода..." -ForegroundColor Gray
    Read-Host
}
