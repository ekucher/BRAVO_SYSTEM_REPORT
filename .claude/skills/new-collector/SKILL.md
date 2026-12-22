---
name: new-collector
description: Порядок додавання колектора або нової секції даних у BRAVO SYSTEM REPORT. Використовуй, коли треба збирати нові дані про Windows-машину.
---

# Новий колектор

Правила коду наведено в `docs/AI_RULES.md` (п. 3-6, 8-9). Тут лише порядок дій і місця, які забувають.

1. **Місце.** Спершу перевір, чи дані не належать до наявного модуля `src/3x-Collectors-*.ps1`:
   розширити його краще, ніж створювати новий. Для нового модуля подивись зайняті номери в `src/`.
   Якщо вільного в діапазоні 30-39 немає, запропонуй літерний суфікс за зразком `39b` і
   погодь назву з користувачем до створення файлу. Наявні модулі не перенумеровуй.
2. **Модель.** Додай секцію з дефолтами в `src/20-ReportModel.ps1`. Для перевірок, що можуть бути
   недоступні, використовуй пару `Status = 'NotChecked'` і `Error = ''`. Підвищ `SchemaVersion`.
3. **Функція** `Get-Bravo<Область>Audit` з `[CmdletBinding()]` і `param()`. За зразок візьми
   `src/36-Collectors-ProcessesServices.ps1`:
   - WMI/CIM через `Get-AuditObject`, дати через `Convert-AuditDateTime`;
   - окремий `try/catch` на кожен незалежний блок, у `catch` виклик `Add-AuditError`;
   - знахідки через `Add-AuditFinding` з конкретною рекомендацією;
   - відфільтровані колекції в `@()`, без синтаксису PowerShell 7;
   - повільні й мережеві перевірки лише в `Deep`/`Forensic`, мережеві також поважають `-Offline`;
   - жодного запису в систему і жодних зовнішніх модулів.
4. **Права.** Перевір поведінку без прав адміністратора. Якщо дані доступні лише з ними, відмова має
   потрапити в `SkippedChecks`, а не в `CollectionErrors`: дивись `Get-BravoElevationOnlySections`
   і `Test-BravoElevationSkip` у `src/10-Core.ps1`.
5. **Підключення.** Додай файл у `src/BRAVO.build.json` і виклик у `src/90-Main.ps1` перед
   `Register-BravoElevationSkippedStatus` та `Update-BravoHealthScore`.
6. **Маскування.** Імена машин і користувачів, домени, IP, MAC, серійні номери й шляхи замаскуй у
   `Invoke-BravoReportSanitization` (`src/45-Sanitize.ps1`). Перевір також тексти знахідок і помилок.
7. **Експорт.** Якщо дані мають бути видимі, додай їх в HTML (значення через
   `ConvertTo-BravoHtmlText`, таблиця через `New-BravoTableToolbarHtml` і клас `data-table`) та CSV.
   Нову вкладку HTML або параметр запуску додавай лише на прямий запит.
8. **Тести.** `tests/<Область>.Tests.ps1` із замоканим вводом: успіх, порожній результат, один елемент,
   виняток. Маскування перевір у `tests/Sanitize.Tests.ps1`. Дані лише синтетичні.
9. **Документація.** `CHANGELOG.md`, `docs/SCHEMA.md` і рядок `SchemaVersion <версія>` у `README.md`
   та `docs/ROADMAP.md`.
10. **Збірка.** `.\Build-BRAVO-SystemReport.ps1 -CreateSha512`, потім нові тести. Якщо PowerShell
    недоступний, скажи користувачу, що збірку треба виконати на Windows.
