#!/bin/bash
# Проверяет готовность текущей ветки к PR и выводит коммиты и список файлов.
# Аргумент: целевая ветка (по умолчанию main).

base=${1:-main}
branch=$(git branch --show-current)

if [ -z "$branch" ] || [ "$branch" = "main" ] || [ "$branch" = "$base" ]; then
  echo "ERROR: нельзя создать PR из ветки '$branch' в '$base'"
  exit 1
fi

if ! git fetch --quiet origin "$base"; then
  echo "ERROR: не удалось получить ветку '$base' из origin"
  exit 1
fi

if [ -n "$(git status --porcelain)" ]; then
  echo "ERROR: есть незакоммиченные изменения"
  git status --short
  exit 1
fi

commits=$(git rev-list --count "origin/$base..HEAD")
if [ "$commits" -eq 0 ]; then
  echo "ERROR: нет коммитов относительно origin/$base"
  exit 1
fi

echo "OK: ветка '$branch' готова к PR в '$base' (коммитов: $commits)"
echo
echo "Коммиты:"
git log "origin/$base..HEAD" --oneline
echo
echo "Изменённые файлы:"
git diff --stat "origin/$base...HEAD"
