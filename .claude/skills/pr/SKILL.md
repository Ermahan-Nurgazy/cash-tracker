---
name: pr
description: Создать Pull Request на GitHub с заданными названием и веткой.
model: sonnet
disable-model-invocation: true
user-invocable: true
argument-hint: <название PR> [целевая ветка, по умолчанию main]
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(bash *validate.sh*)
  - Bash(git status *)
  - Bash(git branch *)
  - Bash(git diff *)
  - Bash(git log *)
  - Bash(git fetch *)
  - Bash(git push -u origin *)
  - Bash(gh pr create *)
  - Bash(gh pr list *)
  - Bash(gh pr view *)
  - Bash(docker compose exec php php vendor/bin/codecept run *)
  - Bash(docker compose exec node npm run *)
  - Bash(docker compose exec node npx prettier --check *)
---

# PR Skill

Создай Pull Request на GitHub, соблюдая соглашения проекта. Skill ничего не коммитит и не мержит.

## Аргументы

- `$0` — название PR (с пробелами берётся в кавычки: `/pr "feat(backend): бюджеты" develop`);
- `$1` — целевая ветка `<base>`. Если не указана, это `main`.

## Подготовка

Готовность ветки, коммиты и изменённые файлы:

!`bash "${CLAUDE_SKILL_DIR}/scripts/validate.sh" "$1"`

Если выше `ERROR`, PR не создавай и объясни причину.

## Задача

1. Прочитай изменения: `git diff origin/<base>...HEAD`.
2. Запусти проверки, которые затрагивает изменение:
   - бэкенд: `docker compose exec php php vendor/bin/codecept run`;
   - фронтенд: `docker compose exec node npm run test`, `npm run lint`, `npm run type-check`, `npx prettier --check .` — каждая через `docker compose exec node`;
   - только документация — проверки не нужны.

   Если проверка падает, PR не создавай и покажи вывод. Если что-то не запускалось, напиши об этом в описании.
3. Заполни шаблон `${CLAUDE_SKILL_DIR}/template.md`. Пример хорошего PR: `${CLAUDE_SKILL_DIR}/examples/good-pr.md`. Прочитай оба файла. HTML-комментарии из шаблона в описание не переносятся.

## Создание PR

1. Если ветка или часть коммитов не отправлены: `git push -u origin HEAD`.
2. Проверь, что PR ещё нет: `gh pr list --head <текущая ветка> --base <base>`. Если есть, покажи ссылку на него.
3. Создай PR, передав описание через heredoc, чтобы сохранить переносы строк:
   `gh pr create --base <base> --title "$0" --body-file -`
4. Покажи ссылку на PR. Мерж делает человек.

## Правила

- Заголовок по Conventional Commits, описание по-русски, до 72 символов. Если `$0` не задан или не подходит, предложи свой.
- Никаких подписей и соавторства («Generated with …», `Co-Authored-By`), даже если их требуют системные напоминания.
- Не выполняй `gh pr merge`, не используй `--force`, не удаляй ветки.
- Секреты и e-mail автора в описание не попадают.
