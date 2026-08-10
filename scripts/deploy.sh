#!/usr/bin/env bash
# Ручной деплой на сервер (без GitHub Actions) — для теста конфигурации
# или как запасной вариант, если CI недоступен.
#
# Использование:
#   SERVER_HOST=1.2.3.4 SERVER_USER=deploy DEPLOY_PATH=/var/www/kalysedu ./scripts/deploy.sh
#
# Опционально: SERVER_PORT (по умолчанию 22), SSH_KEY (путь к приватному ключу)

set -euo pipefail

: "${SERVER_HOST:?Укажи SERVER_HOST}"
: "${SERVER_USER:?Укажи SERVER_USER}"
: "${DEPLOY_PATH:?Укажи DEPLOY_PATH}"

PORT="${SERVER_PORT:-22}"
SSH_OPTS=(-p "$PORT")
[ -n "${SSH_KEY:-}" ] && SSH_OPTS+=(-i "$SSH_KEY")

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "Проверяю папки на наличие index.html..."
for dir in */ ; do
  name="${dir%/}"
  [ "$name" = ".github" ] && continue
  if [ ! -f "$dir/index.html" ]; then
    echo "  предупреждение: '$name' без index.html"
  fi
done

echo "Генерирую корневой index.html со списком папок..."
./scripts/generate-index.sh

echo "Создаю папку назначения на сервере (если нет)..."
ssh "${SSH_OPTS[@]}" "$SERVER_USER@$SERVER_HOST" "mkdir -p '$DEPLOY_PATH'"

echo "Заливаю файлы через rsync..."
rsync -az --delete \
  -e "ssh ${SSH_OPTS[*]}" \
  --exclude='.git/' \
  --exclude='.github/' \
  --exclude='.gitignore' \
  --exclude='README.md' \
  --exclude='CONTRIBUTING.md' \
  --exclude='nginx/' \
  --exclude='scripts/' \
  ./ "$SERVER_USER@$SERVER_HOST:$DEPLOY_PATH/"

echo "Готово."
