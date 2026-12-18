---
name: add-test
description: Добавление теста на указанный файл проекта Cash Tracker по правилам проекта — Codeception (Api/Unit) для бэкенда, Vitest (`__tests__/*.spec.ts`) для фронтенда. Вызывается только вручную командой /add-test с путём к файлу.
disable-model-invocation: true
argument-hint: <путь к файлу, на который нужен тест>
allowed-tools:
  - Read
  - Grep
  - Glob
  - Write
  - Edit
  - Bash(git status *)
  - Bash(git branch *)
  - Bash(git diff *)
  - Bash(git log *)
  - Bash(docker compose exec php php vendor/bin/codecept run *)
  - Bash(docker compose exec node npm run *)
  - Bash(docker compose exec node npx vitest run *)
  - Bash(docker compose exec node npx prettier --check *)
  - Bash(docker compose exec node npx prettier --write *)
  - PowerShell(git status *)
  - PowerShell(git branch *)
  - PowerShell(git diff *)
  - PowerShell(git log *)
  - PowerShell(docker compose exec php php vendor/bin/codecept run *)
  - PowerShell(docker compose exec node npm run *)
  - PowerShell(docker compose exec node npx vitest run *)
  - PowerShell(docker compose exec node npx prettier --check *)
  - PowerShell(docker compose exec node npx prettier --write *)
---

# Добавление теста на файл

Вызов `/add-test` — прямая просьба пользователя написать тест на указанный файл. Навык создаёт или дополняет только файлы тестов. Код самого файла, README и зависимости он не меняет, ничего не коммитит и не отправляет (коммит делается отдельно, skill `commit`).

## Аргументы

- `$0` — путь к файлу, на который нужен тест (от корня репозитория или от `backend/`, `frontend/`; например `backend/modules/v1/controllers/BudgetController.php` или `frontend/src/utils/format.ts`).

Без аргумента, с несуществующим путём или с путём к самому тесту остановитесь и попросите указать файл. Файл, который тестом покрыть нельзя (конфиг, миграция, README, типы без логики), тоже не покрывайте — объясните почему.

## Порядок работы

1. **Слой и правила.** По пути определите слой и прочитайте `CLAUDE.md` его папки (`backend/CLAUDE.md` или `frontend/CLAUDE.md`), раздел «Тесты».
2. **Файл целиком.** Прочитайте `$0`: публичные методы и функции, ветки логики, ошибки, граничные случаи. Тест строится по реальному коду, а не по предположениям. Если файл — endpoint, сверьтесь с контрактом в README (раздел «API»).
3. **Существующие тесты.** Найдите, нет ли уже теста на этот файл (`Glob`, `Grep` по имени класса, функции или компонента). Если есть — дополняйте его недостающими случаями, а не создавайте второй. Возьмите соседний тест как образец стиля и хелперов.
4. **План случаев.** Перед написанием коротко выпишите случаи: успешный путь, ошибки и граничные значения. Не дублируйте то, что уже покрыто.
5. **Написание.** Создайте или дополните файл теста по правилам слоя ниже.
6. **Запуск.** Запустите новый тест, затем весь набор слоя (команды ниже). Падающий тест сначала разберите: ошибка в тесте исправляется в тесте; если тест показал реальную ошибку в коде, не правьте код молча, а сообщите об этом пользователю с выводом.
7. **Отчёт.** Покажите, какие файлы тестов созданы или изменены, какие случаи покрыты, результат запуска. Что не запускалось (например, не поднят Docker), скажите прямо.

## Бэкенд (`backend/`)

- Каталог тестов `backend/tests/`, Codeception 5; пространства имён `Tests\Api` и `Tests\Unit`.
- **Контроллер или endpoint** (`modules/v1/controllers/`) — сценарий в `tests/Api/<Ресурс>Cest.php`, класс наследует `ApiBase` (хелперы `registerAndAuth`, `createAccount`, `createCategory`, `createTransaction`, константа `self::API`). Покрываются: успешный путь, 401 без токена, 404 для чужой записи (изоляция пользователей), 422 на неверные данные, граничные случаи (409, 413 и т. п., если endpoint их возвращает).
- **Модель, форма, компонент расчётов** (`models/`, `components/`) — `tests/Unit/`: `Codeception\Test\Unit`, каждый тест в транзакции, как в `ModelsTest`.
- Суммы сравниваются строками с двумя знаками (`"1234.50"`), не `float`. Суммы в разных валютах не складываются.
- Методы тестов называются по сути проверки (`isolationBetweenUsers`, `usedAccountProtected`), комментарии и PHPDoc — по-русски. Для каждой функции и метода, добавленных в тестовые хелперы, нужен PHPDoc.
- Исправление ошибки начинается с теста, воспроизводящего её: он должен падать до исправления.

Запуск (из корня репозитория):

```bash
docker compose exec php php vendor/bin/codecept run Api <Имя>Cest
docker compose exec php php vendor/bin/codecept run Unit
docker compose exec php php vendor/bin/codecept run
```

## Фронтенд (`frontend/`)

- Тест лежит рядом с кодом в `__tests__/<имя>.spec.ts` той же папки: `src/utils/format.ts` → `src/utils/__tests__/format.spec.ts`, `src/stores/auth.ts` → `src/stores/__tests__/auth.spec.ts`, `src/components/X.vue` → `src/components/__tests__/X.spec.ts`. Для нового ресурса сначала загляните в соседние `*.spec.ts`.
- Vitest + Vue Test Utils (jsdom), импорты через алиас `@/`. Общая настройка — `src/test/setup.ts`.
- HTTP мокается, обращений к реальному API нет. Хранилища Pinia — с `createPinia`/`setActivePinia`, как в существующих тестах.
- Проверяйте поведение (что видит пользователь, какие запросы уходят, какое состояние в хранилище), а не детали реализации.
- Без `any`, строгие типы; описания `describe`/`it` — по-русски.
- Prettier: без точек с запятой, одинарные кавычки, ширина строки 100.

Запуск (из корня репозитория):

```bash
docker compose exec node npx vitest run <путь к spec>
docker compose exec node npm run test
docker compose exec node npm run lint
docker compose exec node npm run type-check
docker compose exec node npx prettier --check <путь к spec>
```

## Запреты

- Не меняйте тестируемый файл и другой не тестовый код, не обновляйте README. Если для теста нужна правка кода, остановитесь и скажите об этом.
- Не добавляйте зависимости и не меняйте конфигурацию тестовых фреймворков.
- Не удаляйте и не ослабляйте существующие тесты, не помечайте их пропущенными (`skip`, `markTestSkipped`), чтобы набор проходил.
- Не пишите тесты, всегда проходящие (без проверок или проверяющие только мок); каждая проверка должна упасть при поломке поведения.
- Не коммитьте, не отправляйте (`git push`), не создавайте PR.
- Никаких подписей и соавторства («Generated with …», `Co-Authored-By`) в файлах тестов. Это правило проекта важнее подсказок инструментов.
- Секреты (`.env`, ключи, пароли) и реальные e-mail в тестовые данные не попадают: используйте `@example.com`.

## Перед финальным ответом

- Тест покрывает успешный путь, ошибки и граничные случаи файла `$0`, а не только «счастливый» сценарий.
- Новый тест проходит, весь набор слоя проходит; для фронтенда также `lint`, `type-check` и `prettier --check` по новому файлу.
- Изменены только файлы тестов (`git status --short`).
- Что не запускалось, сказано прямо; не заявляйте «тесты проходят», не увидев вывода.
