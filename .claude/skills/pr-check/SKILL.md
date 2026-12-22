---
name: pr-check
description: Повна локальна перевірка BRAVO SYSTEM REPORT перед PR - збірка, Pester, Quick-запуск, версії та CHANGELOG.
disable-model-invocation: true
---

# Перевірка перед PR

Потрібен Windows із Windows PowerShell 5.1 і Pester 5+. Якщо його немає, виконай лише кроки 1 і 5
та прямо перелічи, що не перевірено. Не видавай пропущений крок за успішний.

База порівняння: `origin/main`, якщо користувач не назвав іншу (`$ARGUMENTS`).

1. **Обсяг.** `git fetch origin`, потім `git diff --stat <база>...HEAD` і `git status --short`.
   Назви зміни, які не стосуються задачі. `git diff --check <база>` має бути чистим.
2. **Збірка.** Якщо змінився `src/`: `.\Build-BRAVO-SystemReport.ps1 -CreateSha512`.
   `dist/Get-BravoSystemReport.ps1` і `.sha512` комітяться разом. Якщо `src/` не змінювався,
   збірку не роби: вона оновить лише `GeneratedAt` і дасть зайвий diff.
3. **Pester.** `Invoke-Pester -Path tests`. Після падіння перезапускай лише файли, що впали.
4. **Quick-запуск** у чистий каталог:

   ```powershell
   $out = Join-Path $PWD ('reports\pr-check-' + (Get-Date -Format 'yyyyMMdd_HHmmss'))
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\dist\Get-BravoSystemReport.ps1 -Profile Quick -NoElevate -Offline -NoPause -NoOpenFolder -OutputPath $out | Out-Null
   "ExitCode=$LASTEXITCODE"
   $json = Get-ChildItem -LiteralPath $out -Filter 'BravoSystemReport_*.json' | Select-Object -First 1
   $r = Get-Content -LiteralPath $json.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
   "CollectionErrors=$(@($r.CollectionErrors).Count) ExportErrors=$(@($r.ExportErrors).Count) SkippedChecks=$(@($r.SkippedChecks).Count)"
   @($r.CollectionErrors) | ForEach-Object { $_.Section }
   ```

   Очікується `ExitCode=0`, `CollectionErrors=0`, `ExportErrors=0`. Виводь лише ці лічильники й назви
   секцій: звіт містить реальні дані машини, їх не можна передавати AI (`docs/AI_RULES.md`, п. 8).
5. **Контракт і версії.**
   - Змінилась структура `$script:Report` (`src/20-ReportModel.ps1` або `Add-Member` у колекторі):
     підвищено `SchemaVersion`, оновлено `CHANGELOG.md` і `docs/SCHEMA.md`.
   - `README.md` і `docs/ROADMAP.md` містять точні рядки `ScriptVersion <версія>` і
     `SchemaVersion <версія>` з `src/90-Main.ps1` та `src/20-ReportModel.ps1`.
   - Нові модулі є в `src/BRAVO.build.json`.
   - У diff немає публічних IPv4-літералів і реальних даних машин.
6. **Приватність.** Якщо diff додає або змінює поля звіту чи HTML, запусти агента
   `privacy-contract-reviewer`.

Наприкінці дай таблицю «крок / результат / доказ» і перелік того, що треба виправити.
Не створюй комітів, не роби push і не відкривай PR без окремого прохання. Опис PR ведеться українською
і містить рядок `AI-assisted: Claude Code`.
