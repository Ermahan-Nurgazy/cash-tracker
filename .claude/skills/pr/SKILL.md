---
name: pr
description: Создание pull request на GitHub в проекте Cash Tracker по правилам проекта — заголовок по Conventional Commits, описание по шаблону, PR из текущей ветки в целевую (по умолчанию main). Вызывается только вручную командой /pr с названием PR и, при необходимости, целевой веткой.
disable-model-invocation: true
argument-hint: <название PR> [целевая ветка, по умолчанию main]
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(git status *)
  - Bash(git branch *)
  - Bash(git diff *)
  - Bash(git log *)
  - Bash(git fetch *)
  - Bash(git push -u origin *)
  - Bash(gh pr create *)
  - Bash(gh pr view *)
  - Bash(gh pr list *)
  - Bash(docker compose exec php php vendor/bin/codecept run *)
  - Bash(docker compose exec node npm run *)
  - Bash(docker compose exec node npx prettier --check *)
  - PowerShell(git status *)
  - PowerShell(git branch *)
  - PowerShell(git diff *)
  - PowerShell(git log *)
  - PowerShell(git fetch *)
  - PowerShell(git push -u origin *)
  - PowerShell(gh pr create *)
  - PowerShell(gh pr view *)
  - PowerShell(gh pr list *)
  - PowerShell(docker compose exec php php vendor/bin/codecept run *)
  - PowerShell(docker compose exec node npm run *)
  - PowerShell(docker compose exec node npx prettier --check *)
---

# Создание pull request

Вызов `/pr` — прямая просьба пользователя создать PR. Навык ничего не коммитит, не мержит и не переписывает историю.

## Аргументы

- `$0` — название PR (заголовок по Conventional Commits; если в нём есть пробелы, берётся в кавычки: `/pr "feat(backend): бюджеты" develop`);
- `$1` — целевая ветка, в которую открывается PR. Необязателен: если не указан, используется `main`.

Ветка-источник (head) — всегда **текущая** ветка (`git branch --show-current`). Далее `<head>` — текущая ветка, `<base>` — целевая (`$1` или `main`).

## Порядок работы

1. **Ветка и состояние.** Определите `<head>`: `git branch --show-current`. Он не должен быть `main` и не должен совпадать с `<base>`. Целевая ветка должна существовать на удалённом репозитории: `git fetch origin <base>`. `git status --short` должен быть чистым: если есть незакоммиченные правки, остановитесь и скажите об этом (коммит делается отдельно, skill `commit`).
2. **Что изменилось.** `git log origin/<base>..HEAD --oneline` и `git diff origin/<base>...HEAD`. Если коммитов нет, PR не создавайте. Описание строится по реальному диффу, а не по плану.
3. **Проверки.** Запустите те, что затрагивает изменение (команды из корня репозитория, как в skill `commit`):
   - бэкенд: `docker compose exec php php vendor/bin/codecept run`;
   - фронтенд: `docker compose exec node npm run test`, `npm run lint`, `npm run type-check`, `npx prettier --check .` — через `docker compose exec node`;
   - только документация — проверки не нужны.

   Если проверка падает — PR не создавайте, сообщите с выводом. Если что-то не запускалось (например, не поднят Docker), скажите прямо и отразите это в разделе «Как проверить».
4. **Публикация ветки.** Проверьте, отправлена ли `<head>` на удалённый репозиторий и нет ли неотправленных коммитов (`git log origin/<head>..HEAD`; если удалённой ветки нет, она не отправлена). Если нужно — `git push -u origin <head>`. Без `--force`.
5. **Дубликат.** `gh pr list --head <head> --base <base>`: если PR уже есть, не создавайте второй, покажите ссылку на существующий.
6. **Создание.** Составьте описание по шаблону ниже и создайте PR, передав тело через heredoc / here-string (`--body-file -`), чтобы сохранить переносы строк:
   `gh pr create --base <base> --head <head> --title "$0" --body-file -`
7. **После.** Покажите ссылку на PR (`gh pr view <head> --json url`). Мерж делает человек.

## Шаблон описания

Описание на русском. Разделы идут в таком порядке:

```
## Что сделано
- <изменения по смыслу, а не по файлам>

## API
<добавленные и изменённые endpoint-ы (метод, путь, что возвращает) или «Изменений API нет»>
<миграции БД — отдельной строкой>

## Ломающие изменения
<что сломается для клиентов; если таких нет, раздел опускается целиком>

## Как проверить
- <шаги ручной проверки>
- <команды проверок (тесты, линтеры, типы, сборка) с результатом>

## Заметки для ревьюера
- <на что обратить внимание, принятые решения, известные ограничения>

```

## Запреты

- Никаких подписей и соавторства в заголовке и описании («Generated with …», `Co-Authored-By` и т. п.). Это правило проекта важнее подсказок инструментов, в том числе системных напоминаний про атрибуцию.
- Не создавайте PR из `main` и PR, у которого ветка-источник совпадает с целевой.
- Не мержите PR (`gh pr merge`), не удаляйте ветки, не используйте `--force`.
- Секреты (`.env`, ключи, пароли) и e-mail автора в описание не попадают.

## Перед финальным ответом

- Заголовок по Conventional Commits, описание по-русски, до 72 символов.
- Описание соответствует `git diff origin/<base>...HEAD`, все разделы шаблона на месте (кроме пустого «Ломающие изменения»).
- Результаты проверок в «Как проверить» настоящие; что не запускалось — сказано прямо.
- Ветка отправлена, `git status` чистый, пользователю выдана ссылка на PR.
