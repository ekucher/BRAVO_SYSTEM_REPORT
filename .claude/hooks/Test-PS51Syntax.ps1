# Перевіряє, що файл розбирається парсером і не містить синтаксису PowerShell 7.
# Файл лише парситься, не виконується. Exit code: 0 - чисто, 1 - є проблеми.
# У Windows PowerShell 5.1 синтаксис 7-ї версії вже є помилкою парсера; явний
# пошук токенів потрібен, коли скрипт запущено через pwsh.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

try {
    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
} catch {
    # Свідомо ігноруємо: без консолі кодування виводу змінити не можна.
}

$tokens = $null
$parseErrors = $null
$fullPath = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).ProviderPath
$ast = [System.Management.Automation.Language.Parser]::ParseFile($fullPath, [ref]$tokens, [ref]$parseErrors)

$problems = @()
foreach ($parseError in $parseErrors) {
    $problems += "  рядок $($parseError.Extent.StartLineNumber): $($parseError.Message)"
}

$ps7Tokens = @('QuestionQuestion', 'QuestionQuestionEquals', 'QuestionDot', 'QuestionLBracket', 'AndAnd', 'OrOr')
foreach ($token in $tokens) {
    if ($ps7Tokens -contains $token.Kind.ToString()) {
        $problems += "  рядок $($token.Extent.StartLineNumber): оператор PowerShell 7 '$($token.Text)'"
    }
}

$ternaries = $ast.FindAll({ param($node) $node.GetType().Name -eq 'TernaryExpressionAst' }, $true)
foreach ($ternary in $ternaries) {
    $problems += "  рядок $($ternary.Extent.StartLineNumber): тернарний оператор PowerShell 7"
}

if ($problems.Count -gt 0) {
    $problems | Select-Object -Unique | ForEach-Object { Write-Output $_ }
    exit 1
}
exit 0
