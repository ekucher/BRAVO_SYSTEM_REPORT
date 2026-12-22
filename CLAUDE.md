# BRAVO SYSTEM REPORT

Локальний read-only аудит Windows на Windows PowerShell 5.1. Модулі `src/*.ps1` збираються
в один runtime-скрипт `dist/Get-BravoSystemReport.ps1` за маніфестом `src/BRAVO.build.json`.

Обов'язкові правила проєкту (у разі конфлікту пріоритет має PROJECT_RULES):

@docs/PROJECT_RULES.md
@docs/AI_RULES.md

## Команди (Windows)

```powershell
# Збірка dist + SHA512, після кожної зміни в src/
.\Build-BRAVO-SystemReport.ps1 -CreateSha512

# Один тестовий файл / весь набір (Pester 5+)
Invoke-Pester -Path tests\Sanitize.Tests.ps1
Invoke-Pester -Path tests

# Швидкий запуск без UAC, пауз і зовнішніх запитів
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\dist\Get-BravoSystemReport.ps1 -Profile Quick -NoElevate -Offline -NoPause -NoOpenFolder -OutputPath .\reports\local
```

Повний набір тестів і запуск звіту потребують Windows. На Linux (`pwsh`) працюють лише збірка,
parser check і тести, перелічені в `.github/workflows/powershell-static-check.yml`.
Якщо PowerShell недоступний, прямо скажи, що `dist` не перезібрано і тести не запускались.

## Що легко зламати

- `dist/` закритий для ручних правок у `.claude/settings.json`; змінюй `src/` і запускай збірку.
- Файл `.ps1`, записаний без BOM, Windows PowerShell 5.1 читає як ANSI і псує кирилицю.
  Хук `.claude/hooks/check-ps1.sh` перевіряє BOM, CRLF і синтаксис 5.1 після кожної правки.
- У 5.1 одиночний `PSCustomObject` не має `.Count`: обгортай відфільтровані колекції в `@()`.
- Нове поле звіту з чутливими даними треба замаскувати в `src/45-Sanitize.ps1`.
- `reports/` містить реальні дані машини: не читай звіти цілком і не цитуй їх у PR чи тестах.

## Скіли й агенти

- `/pr-check`: повна локальна перевірка перед PR.
- `new-collector`: порядок додавання нового колектора.
- `privacy-contract-reviewer`: перевірка маскування, HTML-екранування і контракту звіту.
