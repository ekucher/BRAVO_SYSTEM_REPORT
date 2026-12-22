#!/usr/bin/env bash
# PostToolUse-хук: перевіряє щойно змінений .ps1/.psm1/.psd1 на UTF-8 BOM, CRLF
# і синтаксис Windows PowerShell 5.1 (docs/AI_RULES.md, п. 4-5).
# Файл не змінює. Код 2 повертає текст помилки Claude, щоб він її виправив.
# Працює в Git Bash на Windows і в bash на Linux, без jq і Python.

input=$(cat)
file=$(printf '%s' "$input" | grep -oE '"file_path"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"' | head -n 1 |
  sed -E 's/^"file_path"[[:space:]]*:[[:space:]]*"//; s/"$//; s/\\\\/\//g')

case "$file" in
  *.ps1|*.psm1|*.psd1) ;;
  *) exit 0 ;;
esac
[ -s "$file" ] || exit 0

problems=""

if [ "$(head -c 3 "$file" | od -An -tx1 | tr -d ' \n')" != "efbbbf" ]; then
  problems="${problems}- немає UTF-8 BOM: Windows PowerShell 5.1 прочитає кирилицю як ANSI
"
fi

# od замість grep: у Git Bash grep може приховувати CR.
lf_only=$(od -An -v -tx1 "$file" | tr -s ' \n' '\n\n' | awk '$1 == "0a" && prev != "0d" { n++ } NF { prev = $1 } END { print n + 0 }')
if [ "$lf_only" -gt 0 ]; then
  problems="${problems}- рядків із LF замість CRLF: $lf_only
"
fi

if [ -n "$problems" ]; then
  problems="${problems}  Виправлення: sed -b -i -e '1s/^\\xEF\\xBB\\xBF//' -e 's/\\r\$//' -e 's/\$/\\r/' -e '1s/^/\\xEF\\xBB\\xBF/' \"$file\"
"
fi

# powershell.exe - справжній парсер 5.1; pwsh - запасний варіант для Linux.
ps_host=$(command -v powershell.exe || command -v pwsh || true)
if [ -n "$ps_host" ]; then
  if ! syntax=$("$ps_host" -NoProfile -ExecutionPolicy Bypass \
      -File "$(dirname "$0")/Test-PS51Syntax.ps1" -Path "$file" 2>&1); then
    problems="${problems}- синтаксис, несумісний з Windows PowerShell 5.1:
${syntax}
"
  fi
fi

if [ -n "$problems" ]; then
  printf '[ERROR] %s\n%s' "$file" "$problems" >&2
  exit 2
fi
exit 0
