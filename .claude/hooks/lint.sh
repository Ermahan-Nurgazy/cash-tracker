#!/bin/bash
# Хук PostToolUse: форматирует (Prettier) и проверяет (ESLint) изменённый файл фронтенда.
# Инструменты запускаются в контейнере node, поэтому контейнеры должны быть запущены.
# Код выхода 2 передаёт вывод ошибок Claude.

FILE_PATH=$(jq -r '.tool_input.file_path // empty' | tr -d '\r' | tr '\134' '/')

case "$FILE_PATH" in
  */frontend/*.ts | */frontend/*.vue) ;;
  *) exit 0 ;;
esac

cd "$CLAUDE_PROJECT_DIR" || exit 1
RELATIVE="${FILE_PATH##*/frontend/}"

# Сначала Prettier, затем ESLint: последовательно, чтобы не переписывать файл одновременно.
{
  docker compose exec -T node npx prettier --write --ignore-unknown "$RELATIVE" &&
    docker compose exec -T node npx eslint --fix "$RELATIVE"
} 1>&2 || exit 2
