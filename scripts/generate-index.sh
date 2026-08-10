#!/usr/bin/env bash
# Генерирует корневой index.html со списком папок учеников.
# Запускается перед деплоем (из workflow или scripts/deploy.sh),
# результат не коммитится в git — файл появляется только на сервере.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

EXCLUDE=(.git .github scripts nginx node_modules)

links=""
for dir in */ ; do
  name="${dir%/}"
  skip=0
  for ex in "${EXCLUDE[@]}"; do
    [ "$name" = "$ex" ] && skip=1 && break
  done
  [ "$skip" = 1 ] && continue
  [ -f "$dir/index.html" ] || continue
  links="$links<li><a href=\"./$name/\">$name</a></li>\n"
done

cat > index.html <<HTML
<!doctype html>
<html lang="ru">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Проекты учеников</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #f5f5f7; color: #1d1d1f; margin: 0; padding: 2rem; }
    h1 { margin-bottom: 1.5rem; }
    ul { list-style: none; padding: 0; max-width: 480px; display: grid; gap: 0.5rem; }
    li a {
      display: block; padding: 0.75rem 1rem; background: #fff; border-radius: 10px;
      box-shadow: 0 1px 3px rgba(0,0,0,0.1); text-decoration: none; color: #0071e3; font-weight: 600;
    }
    li a:hover { background: #f0f7ff; }
  </style>
</head>
<body>
  <h1>Проекты учеников</h1>
  <ul>
$(echo -e "$links")
  </ul>
</body>
</html>
HTML

echo "Сгенерирован index.html ($(echo "$links" | grep -c '<li>' || true) папок)"
