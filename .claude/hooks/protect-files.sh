#!/bin/bash

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' | tr -d '\r' | tr '\134' '/')

# Шаблон переменных окружения редактировать можно
[[ "${FILE_PATH##*/}" == ".env.example" ]] && exit 0

# Паттерны защищённых файлов
PROTECTED=(
  ".env"
  "backend/composer.lock"
  "frontend/package-lock.json"
)

for pattern in "${PROTECTED[@]}"; do
  if [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "Заблокировано: $FILE_PATH — защищённый файл '$pattern'" >&2
    exit 2
  fi
done

exit 0
