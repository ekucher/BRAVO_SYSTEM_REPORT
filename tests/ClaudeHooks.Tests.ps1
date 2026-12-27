# MODULE: tests/ClaudeHooks.Tests.ps1
# Перевірка .claude/hooks/Test-PS51Syntax.ps1: хук має пропускати чинні модулі
# й відхиляти синтаксис PowerShell 7. Не залежить від Windows, тому входить і
# до powershell-static-check.yml (pwsh), і до повного набору (5.1).

Describe 'Test-PS51Syntax.ps1' {
    BeforeAll {
        $script:Checker = Join-Path $PSScriptRoot '../.claude/hooks/Test-PS51Syntax.ps1'
        $script:HostExe = (Get-Process -Id $PID).Path

        function Invoke-SyntaxChecker {
            param([string]$Path)
            $null = & $script:HostExe -NoProfile -File $script:Checker -Path $Path
            return $LASTEXITCODE
        }
    }

    It 'пропускає чинний модуль <_>' -ForEach @('10-Core.ps1', '45-Sanitize.ps1', '90-Main.ps1') {
        Invoke-SyntaxChecker -Path (Join-Path $PSScriptRoot "../src/$_") | Should -Be 0
    }

    It 'відхиляє <Name>' -ForEach @(
        @{ Name = 'оператор ??'; Code = '$a = $b ?? 1' }
        @{ Name = 'оператор ??='; Code = '$a ??= 1' }
        @{ Name = 'оператор ?.'; Code = '${a}?.Length' }
        @{ Name = 'тернарний оператор'; Code = '$a = $b ? 1 : 2' }
        @{ Name = 'оператор &&'; Code = 'Get-Date && Get-Date' }
        @{ Name = 'звичайну помилку парсера'; Code = 'if ($a) {' }
    ) {
        $path = Join-Path $TestDrive 'sample.ps1'
        Set-Content -LiteralPath $path -Value $Code -Encoding UTF8
        Invoke-SyntaxChecker -Path $path | Should -Be 1
    }

    It 'не плутає псевдонім ? (Where-Object) з тернарним оператором' {
        $path = Join-Path $TestDrive 'alias.ps1'
        Set-Content -LiteralPath $path -Value '1..3 | ? { $_ -gt 1 }' -Encoding UTF8
        Invoke-SyntaxChecker -Path $path | Should -Be 0
    }
}
