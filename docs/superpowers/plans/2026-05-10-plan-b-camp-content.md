# Lamp Labs Camp Content — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Наполнить репозиторий `camp` — Knowledge Base, шаблоны проектов, инфраструктурные скрипты — и опубликовать как GitHub Pages.

**Architecture:** Markdown-файлы в `docs/` публикуются через MkDocs (GitHub Actions). Каждый проект в `projects/` имеет одинаковую структуру. Bash-скрипты в `infra/ssh/` запускаются организатором вручную перед практикой.

**Tech Stack:** Markdown + MkDocs Material + GitHub Actions + Bash

**Working directory:** `/Users/igorkuzminykh/work/camp`

---

## File Map

```
camp/
├── mkdocs.yml                         ← конфигурация MkDocs
├── .github/
│   └── workflows/
│       └── docs.yml                   ← GitHub Actions: деплой на Pages
├── docs/
│   ├── index.md                       ← главная страница
│   ├── git/
│   │   ├── basics.md
│   │   ├── workflow.md
│   │   └── cheatsheet.md
│   ├── ssh/
│   │   ├── connect.md
│   │   └── basics.md
│   ├── docker/
│   │   ├── basics.md
│   │   └── compose.md
│   ├── llm/
│   │   ├── how-to-use.md
│   │   ├── prompts.md
│   │   └── pitfalls.md
│   ├── practice/
│   │   ├── rules.md
│   │   ├── onboarding-checklist.md
│   │   ├── demo-format.md
│   │   ├── evaluation.md
│   │   ├── daily-sync.md
│   │   ├── mentor-model.md
│   │   └── retrospective.md
│   └── faq.md
├── projects/
│   ├── 01-ai-assistant/
│   │   ├── README.md
│   │   ├── MVP.md
│   │   ├── SCOPE.md
│   │   ├── EVAL.md
│   │   └── starter/
│   │       ├── docker-compose.yml
│   │       └── .env.example
│   ├── 02-mini-dashboard/    (аналогично)
│   ├── 03-automation-bot/    (аналогично)
│   └── 04-dev-tool/          (аналогично)
└── infra/
    ├── README.md
    ├── runbook.md
    ├── coolify/
    │   └── deploy-template.yml
    ├── nginx/
    │   └── subdomain-template.conf
    └── ssh/
        ├── setup-vps.sh
        └── teardown-vps.sh
```

---

## Task 1: MkDocs setup + GitHub Actions

**Files:**
- Create: `mkdocs.yml`
- Create: `.github/workflows/docs.yml`
- Create: `docs/index.md`

- [ ] **Step 1: Создать `mkdocs.yml`**:

```yaml
site_name: Lamp Labs Camp 2026
site_url: https://lamp-labs2026.github.io/camp
site_description: Материалы практики Lamp Labs 2026

theme:
  name: material
  language: ru
  palette:
    scheme: slate
    primary: indigo
    accent: indigo
  features:
    - navigation.tabs
    - navigation.sections
    - navigation.top
    - search.highlight
    - content.code.copy

nav:
  - Главная: index.md
  - Git:
      - Основы: git/basics.md
      - Workflow: git/workflow.md
      - Шпаргалка: git/cheatsheet.md
  - SSH и VPS:
      - Что такое SSH: ssh/basics.md
      - Подключение: ssh/connect.md
  - Docker:
      - Основы: docker/basics.md
      - Compose: docker/compose.md
  - AI-разработка:
      - Как работать с LLM: llm/how-to-use.md
      - Примеры промптов: llm/prompts.md
      - Ловушки и ошибки: llm/pitfalls.md
  - Практика:
      - Правила и дедлайны: practice/rules.md
      - Чеклист онбординга: practice/onboarding-checklist.md
      - Формат демо: practice/demo-format.md
      - Критерии оценки: practice/evaluation.md
      - Daily sync: practice/daily-sync.md
      - Модель менторства: practice/mentor-model.md
      - Ретроспектива: practice/retrospective.md
  - FAQ: faq.md

plugins:
  - search

markdown_extensions:
  - admonition
  - pymdownx.details
  - pymdownx.superfences
  - pymdownx.highlight:
      anchor_linenums: true
  - pymdownx.inlinehilite
  - pymdownx.tabbed:
      alternate_style: true
  - attr_list
  - md_in_html
```

- [ ] **Step 2: Создать `.github/workflows/docs.yml`**:

```yaml
name: Deploy docs

on:
  push:
    branches: [main]
    paths:
      - 'docs/**'
      - 'mkdocs.yml'

permissions:
  contents: read
  pages: write
  id-token: write

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.x'
      - run: pip install mkdocs-material
      - run: mkdocs build
      - uses: actions/upload-pages-artifact@v3
        with:
          path: site/
      - uses: actions/deploy-pages@v4
```

- [ ] **Step 3: Создать `docs/index.md`**:

```markdown
# Lamp Labs Camp 2026

Добро пожаловать на практику **Lamp Labs**!

Здесь всё, что тебе нужно: гайды, правила, шаблоны проектов.

## Быстрый старт

1. **Пройди чеклист онбординга** → [Чеклист](practice/onboarding-checklist.md)
2. **Разберись с Git** → [Git основы](git/basics.md)
3. **Подключись к VPS** → [SSH подключение](ssh/connect.md)
4. **Изучи свой проект** → папка `projects/` в GitHub репозитории команды
5. **Начинай строить** → [Как работать с AI](llm/how-to-use.md)

## Структура практики

| Дни | Фаза |
|-----|------|
| День 1 | Онбординг, знакомство, setup |
| Дни 2–3 | Выбор scope, планирование, первый деплой |
| Дни 4–6 | Активная разработка |
| **День 7** | **Checkpoint: промежуточное демо** |
| Дни 8–12 | Развитие MVP, тестирование, фиксы |
| День 13 | Финальная подготовка, документация |
| **День 14** | **Demo Day** |

## Нужна помощь?

Напиши `/chat` в боте — соединим с ментором.
```

- [ ] **Step 4: Установить MkDocs локально и проверить**

```bash
pip install mkdocs-material
mkdocs serve
```

Открыть `http://127.0.0.1:8000` — проверить что главная страница открывается.

- [ ] **Step 5: Commit**

```bash
git add mkdocs.yml .github/ docs/index.md
git commit -m "feat: add MkDocs setup and GitHub Actions deploy"
```

---

## Task 2: Knowledge Base — Git, SSH, Docker

**Files:** `docs/git/`, `docs/ssh/`, `docs/docker/`

Контент пишется максимально просто — уровень BEGINNER-студента.

- [ ] **Step 1: Создать `docs/git/basics.md`**:

```markdown
# Git: основы

Git — это система контроля версий. Она помогает команде работать над одним кодом одновременно и не затирать изменения друг друга.

## Основные команды

### Скачать репозиторий
```bash
git clone https://github.com/lamp-labs2026/team-alpha
cd team-alpha
```

### Посмотреть статус
```bash
git status
```

### Сохранить изменения
```bash
git add .                          # добавить все файлы
git commit -m "feat: add login"    # создать snapshot
```

### Отправить на GitHub
```bash
git push
```

### Получить изменения от команды
```bash
git pull
```

### Создать ветку для фичи
```bash
git checkout -b feat/my-feature
```

## Правила

- Не коммить прямо в `main`
- Одна фича = одна ветка
- Пишите осмысленные сообщения коммитов: `feat:`, `fix:`, `docs:`

!!! tip "Не знаешь что делать?"
    `git status` — твой лучший друг. Запусти его и прочитай что там написано.
```

- [ ] **Step 2: Создать `docs/git/workflow.md`**:

```markdown
# Git: workflow команды

## Типичный цикл работы

```bash
# 1. Обновить main
git checkout main
git pull

# 2. Создать ветку для задачи
git checkout -b feat/user-auth

# 3. Работай, коммить по ходу
git add .
git commit -m "feat: add login form"
git commit -m "feat: connect to backend"

# 4. Отправить ветку
git push -u origin feat/user-auth

# 5. Открыть Pull Request на GitHub
# Зайти на github.com → ваш репо → "Compare & pull request"

# 6. Teammate делает review → merge
```

## Если что-то пошло не так

```bash
# Откатить незакоммиченные изменения
git checkout -- .

# Посмотреть историю
git log --oneline

# Посмотреть что изменилось
git diff
```

!!! warning "Конфликт при pull?"
    Открой файл с конфликтом, найди `<<<<<<< HEAD` — это твои изменения.
    После `=======` — изменения из main. Выбери нужное, удали маркеры, закоммить.
```

- [ ] **Step 3: Создать `docs/git/cheatsheet.md`**:

```markdown
# Git: шпаргалка

| Что сделать | Команда |
|---|---|
| Скачать репо | `git clone <url>` |
| Статус | `git status` |
| Добавить файлы | `git add .` |
| Закоммитить | `git commit -m "feat: ..."` |
| Отправить | `git push` |
| Получить | `git pull` |
| Новая ветка | `git checkout -b feat/name` |
| Переключить ветку | `git checkout main` |
| История | `git log --oneline` |
| Что изменилось | `git diff` |
```

- [ ] **Step 4: Создать `docs/ssh/basics.md`** и **`docs/ssh/connect.md`**:

`docs/ssh/basics.md`:
```markdown
# SSH: что это и зачем

SSH (Secure Shell) — это способ подключиться к удалённому серверу через терминал.

Представь: VPS — это компьютер в датацентре. У тебя нет монитора и клавиатуры для него.
SSH — это как "удалённый рабочий стол", только текстовый.

## Что ты получишь

После подключения ты окажешься в терминале сервера — можно запускать команды,
деплоить проект, смотреть логи.
```

`docs/ssh/connect.md`:
```markdown
# SSH: подключение к VPS

Твои данные для подключения пришли в Telegram-боте командой `/status`.

## macOS и Linux

Открой Terminal:
```bash
ssh camp26-team-alpha@95.x.x.x
# Введи пароль из бота
```

## Windows

Используй PowerShell (встроен) или [Windows Terminal](https://aka.ms/terminal):
```powershell
ssh camp26-team-alpha@95.x.x.x
```

!!! tip "Первый раз"
    При первом подключении увидишь вопрос про fingerprint — напиши `yes` и Enter.

## Что делать после подключения

```bash
# Поменяй пароль
passwd

# Посмотри что уже задеплоено
docker ps

# Посмотри логи
docker logs <container-name>
```
```

- [ ] **Step 5: Создать `docs/docker/basics.md`** и **`docs/docker/compose.md`**:

`docs/docker/basics.md`:
```markdown
# Docker: основы

Docker — упаковывает твоё приложение вместе со всеми зависимостями в контейнер.

**Проблема без Docker:** "У меня работает, а на сервере нет"
**Решение:** контейнер одинаково работает везде

## Ключевые понятия

- **Image** — шаблон (рецепт)
- **Container** — запущенный экземпляр image (готовое блюдо)
- **Dockerfile** — инструкция как собрать image
- **docker-compose** — запускает несколько контейнеров вместе

## Базовые команды

```bash
docker ps                    # показать запущенные контейнеры
docker logs <name>           # логи контейнера
docker exec -it <name> sh    # зайти внутрь контейнера
docker restart <name>        # перезапустить
```
```

`docs/docker/compose.md`:
```markdown
# Docker Compose: работа с проектом

В вашем стартере уже есть `docker-compose.yml`. Вам не нужно писать его с нуля.

## Основные команды

```bash
# Поднять всё (в фоне)
docker compose up -d

# Посмотреть статус
docker compose ps

# Логи всех сервисов
docker compose logs -f

# Логи конкретного сервиса
docker compose logs -f backend

# Остановить
docker compose down

# Пересобрать после изменений кода
docker compose up -d --build
```

## Типичный workflow деплоя

```bash
git pull                      # получить новый код
docker compose up -d --build  # пересобрать и запустить
docker compose logs -f        # проверить что всё ок
```
```

- [ ] **Step 6: Commit**

```bash
git add docs/git/ docs/ssh/ docs/docker/
git commit -m "docs: add Git, SSH, Docker knowledge base"
```

---

## Task 3: Knowledge Base — LLM + Practice docs

**Files:** `docs/llm/`, `docs/practice/`, `docs/faq.md`

- [ ] **Step 1: Создать `docs/llm/how-to-use.md`**:

```markdown
# Как работать с AI

У вас есть доступ к AI через командный API-ключ (`/status` в боте).

## Золотые правила

1. **AI — ускоритель, не замена мышлению.** Прочитай код который сгенерировал AI.
2. **Итерируй.** Первый ответ почти никогда не идеален — уточняй.
3. **Давай контекст.** Чем больше AI знает о задаче, тем лучше ответ.
4. **Проверяй.** AI уверенно пишет неверный код. Тестируй.

## Как подключиться

```python
from openai import OpenAI

client = OpenAI(
    base_url="https://ai.lamplab.ru/v1",
    api_key="sk-team-alpha-xxxxxxxx",  # твой ключ из /status
)

response = client.chat.completions.create(
    model="deepseek-chat",
    messages=[{"role": "user", "content": "Напиши hello world на Python"}]
)
print(response.choices[0].message.content)
```

```typescript
import OpenAI from 'openai';

const client = new OpenAI({
  baseURL: 'https://ai.lamplab.ru/v1',
  apiKey: 'sk-team-alpha-xxxxxxxx',
});

const response = await client.chat.completions.create({
  model: 'deepseek-chat',
  messages: [{ role: 'user', content: 'Hello!' }],
});
```

## Следи за квотой

```
/quota  ← команда в боте покажет сколько токенов осталось
```
```

- [ ] **Step 2: Создать `docs/llm/prompts.md`** и **`docs/llm/pitfalls.md`**:

`docs/llm/prompts.md`:
```markdown
# Примеры промптов для разработки

## Написать функцию

```
Напиши TypeScript функцию, которая принимает массив пользователей [{id, name, email}]
и возвращает объект где ключ — email, значение — имя пользователя.
Добавь JSDoc и обработку дублирующихся email (выбирать первый).
```

## Дебаг ошибки

```
Вот ошибка из логов:
<вставь стектрейс>

Вот мой код:
<вставь код>

Что происходит и как исправить?
```

## Написать API endpoint

```
Напиши FastAPI endpoint POST /api/analyze который:
- Принимает JSON: {"text": "string"}
- Вызывает OpenAI API для анализа тональности (positive/negative/neutral)
- Возвращает JSON: {"sentiment": "positive", "confidence": 0.95}
- Использует переменную окружения OPENAI_API_KEY
```

## Code review

```
Сделай code review этого кода. Найди: баги, проблемы с безопасностью,
возможные улучшения. Будь конкретным:
<вставь код>
```
```

`docs/llm/pitfalls.md`:
```markdown
# Ловушки и ошибки при работе с AI

## ❌ Слепое копирование кода

AI может уверенно написать код с ошибками. **Всегда читай перед запуском.**

## ❌ Слишком большой контекст за раз

Не давай AI весь проект и просьбу "исправь всё". Декомпозируй на маленькие задачи.

## ❌ Не проверять галлюцинации

AI придумывает несуществующие библиотеки, методы, API endpoints. Проверяй документацию.

## ❌ Потерять контроль над архитектурой

AI не знает твою архитектуру. Объясняй контекст: "У меня REST API на FastAPI, PostgreSQL через SQLAlchemy, вот структура БД..."

## ✅ Правильный цикл

1. Напиши задачу чётко
2. Получи код от AI
3. Прочитай код
4. Запусти
5. Если что-то не так — объясни AI что именно не так
6. Повтори

## ✅ Если AI сломал проект

```bash
git diff          # посмотри что изменилось
git checkout .    # откатить все незакоммиченные изменения
```
Поэтому коммитьте почаще!
```

- [ ] **Step 3: Создать `docs/practice/rules.md`**:

```markdown
# Правила практики

## Дедлайны

| Событие | Когда |
|---|---|
| Старт, онбординг | День 1 |
| Scope зафиксирован | День 3 |
| **Checkpoint (промежуточное демо)** | **День 7** |
| Финальная доработка | Дни 8–13 |
| **Demo Day** | **День 14** |

## Checkpoint (День 7)

Каждая команда делает 5-минутное неформальное демо:
- Что есть прямо сейчас (живое демо или скриншоты)
- Что изменили в scope (это нормально!)
- Что точно успеют к Demo Day

Цель — не оценка, а выявить застрявшие команды и скорректировать курс.

## Правила работы в команде

- Все задачи ведём в GitHub Issues или доске (Trello, Notion — на выбор)
- Каждая фича — отдельная ветка и Pull Request
- Коммиты пишем на русском или английском, но осмысленно
- Не пушим в `main` напрямую

## Что нужно сдать к Demo Day

- [ ] Рабочий MVP по URL (задеплоен!)
- [ ] README с описанием и инструкцией запуска
- [ ] Короткая презентация (5–7 минут)
- [ ] Ретроспектива заполнена в боте
```

- [ ] **Step 4: Создать `docs/practice/onboarding-checklist.md`**:

```markdown
# Чеклист онбординга (День 1)

Выполни все пункты в первый день. Если что-то не работает — напиши `/chat` в боте.

## Шаг 1: Telegram-бот

- [ ] Зарегистрировался в боте (`/register`)
- [ ] Получил сообщение с доступами (если нет — напиши организатору)
- [ ] Написал `/status` — получил карточку с реквизитами

## Шаг 2: GitHub

- [ ] Принял приглашение в org `lamp-labs2026` (проверь email)
- [ ] Видишь репозиторий своей команды `lamp-labs2026/team-N`
- [ ] Склонировал репо локально:
  ```bash
  git clone https://github.com/lamp-labs2026/team-N
  ```

## Шаг 3: VPS

- [ ] Подключился по SSH (инструкция → [SSH подключение](../ssh/connect.md))
- [ ] Поменял пароль (`passwd`)
- [ ] Запустил `docker ps` — видишь список контейнеров

## Шаг 4: Стартер

- [ ] В репозитории есть папка `starter/`
- [ ] Запустил стартер:
  ```bash
  cp .env.example .env
  docker compose up -d
  ```
- [ ] Открыл `http://localhost:PORT` — приложение работает

## Шаг 5: AI-доступ

- [ ] Проверил доступ к AI:
  ```bash
  curl https://ai.lamplab.ru/v1/models \
    -H "Authorization: Bearer sk-team-alpha-xxxxxxxx"
  ```
  (свой ключ из `/status`)

✅ **Все пункты выполнены? Можно начинать строить!**
```

- [ ] **Step 5: Создать остальные practice docs**

`docs/practice/demo-format.md`:
```markdown
# Формат Demo Day

**Длительность:** 5–7 минут на команду + 3 минуты вопросов

## Структура презентации

1. **Проблема** (30 сек) — какую задачу решает ваш продукт
2. **Демо** (2–3 мин) — живой показ работающего MVP по URL
3. **Как сделано** (1 мин) — стек, ключевые решения
4. **Что не успели и почему** (30 сек) — честно
5. **Что бы сделали дальше** (30 сек) — roadmap

## Критерии хорошего демо

- Открывается по URL в реальном браузере (не localhost!)
- Показываете реальный кейс использования, не технические детали
- Честно говорите о scope и что не успели
```

`docs/practice/evaluation.md`:
```markdown
# Критерии оценки

| Критерий | Вес |
|---|---|
| Working MVP задеплоен и открывается по URL | 30% |
| Презентация и demo | 20% |
| Product thinking (scope, решение задачи) | 15% |
| Командная работа и git-история | 15% |
| Код и читаемость | 10% |
| Engineering process (PRs, commits, ветки) | 10% |

!!! tip "Самое важное"
    30% за деплой. Если проект не открывается по URL — он не существует.
    Деплойте рано и часто, не ждите финального дня.
```

`docs/practice/daily-sync.md`:
```markdown
# Daily Sync

Каждый день 10-минутная встреча команды (текст в чате или голос).

## Формат (по кругу, каждый за 1–2 мин)

1. Что сделал вчера
2. Что делаю сегодня
3. Есть ли блокер (что мешает)

## Если есть блокер

- Блокер технический → попробуй AI, потом `/chat` к ментору
- Блокер организационный → Project-координатор разбирается
- Блокер с scope → обсуждаем командой + фиксируем в Issues
```

`docs/practice/mentor-model.md`:
```markdown
# Модель менторства

## Структура

- Каждая команда закреплена за **одним основным ментором**
- Есть один резервный ментор на все команды

## Что делают менторы

- Ежедневный асинхронный check-in (текст или голосовое в чате команды)
- Помогают с architecture decisions и scope
- Помогают дебажить критичные проблемы (не бытовые баги)

## Как получить помощь

- **Асинхронно:** напиши вопрос в чат команды — ментор ответит в течение 2 часов (рабочее время)
- **Синхронно:** напиши `/chat` в боте или попроси координатора организовать звонок
- **Office hours:** ежедневно 18:00–18:30, любой может прийти

## Чего НЕ делают менторы

- Не пишут код за команду
- Не решают каждый баг
- Не доступны 24/7
```

`docs/practice/retrospective.md`:
```markdown
# Ретроспектива

Заполняется через Telegram-бота в последний день практики.

## Вопросы для каждого участника

1. Что было самым ценным на практике?
2. Что было самым сложным?
3. Что мы должны улучшить в следующий раз?
4. Оцени свой вклад в команду (1–5)
5. Оцени работу команды в целом (1–5)

## Вопросы для команды (заполняет координатор)

1. Насколько хорошо распределили scope? Что оставили бы на потом?
2. Что помогло больше всего — AI, менторы, самостоятельное изучение?
3. Что бы вы сделали иначе?
```

- [ ] **Step 6: Создать `docs/faq.md`**:

```markdown
# FAQ

## Не могу подключиться по SSH

Проверь: правильный ли хост и юзер (`/status` в боте). Попробуй `ping 95.x.x.x`.
Если не помогает — `/chat` в боте.

## Забыл пароль от VPS

Напиши `/chat` в боте — организатор сбросит пароль.

## Закончились AI-токены

Напиши координатору — возможно выдадут дополнительный лимит или переключим модель.

## Потерял API-ключ

Напиши `/status` в боте — там все реквизиты.

## Git: говорит "conflict"

Читай [Git workflow](git/workflow.md#если-что-то-пошло-не-так). Если не помогает — `/chat`.

## Проект не открывается по URL после деплоя

```bash
docker compose logs -f   # смотри логи
docker compose ps        # проверь что контейнеры запущены
```
Убедись что порт открыт в Coolify. Если нет — `/chat`.

## Не успеваем сделать всё что планировали

Это нормально. Обрезай scope на Day 7 checkpoint — лучше сдать меньше работающего,
чем больше сломанного.
```

- [ ] **Step 7: Commit**

```bash
git add docs/llm/ docs/practice/ docs/faq.md
git commit -m "docs: add LLM guides and practice documentation"
```

---

## Task 4: Project Templates

**Files:** `projects/01-ai-assistant/`, `projects/02-mini-dashboard/`, `projects/03-automation-bot/`, `projects/04-dev-tool/`

- [ ] **Step 1: Создать `projects/01-ai-assistant/README.md`**:

```markdown
# Проект: AI-ассистент

Создайте AI-ассистента, который решает **одну конкретную задачу** хорошо.

## Примеры идей

- Ассистент для подготовки к экзаменам (загружаешь конспект → задаёт вопросы)
- Помощник для написания кода (специализированный под ваш стек)
- Summarizer для длинных текстов
- AI-reviewer для текстов/эссе

## Рекомендуемый стек

**Frontend:** Next.js / Vite + React / plain HTML  
**Backend:** FastAPI (Python) или Node.js/Express  
**AI:** DeepSeek через командный API-ключ (OpenAI-совместимый)  
**Deploy:** Docker Compose + Coolify

## Быстрый старт

```bash
cp starter/.env.example starter/.env
# Вписать API_KEY из /status в боте
docker compose -f starter/docker-compose.yml up -d
```
```

- [ ] **Step 2: Создать `projects/01-ai-assistant/MVP.md`**:

```markdown
# MVP: что нужно сдать

- [ ] Работающий UI (веб-страница или Telegram-бот)
- [ ] Пользователь может ввести запрос и получить ответ от AI
- [ ] Решается ровно одна конкретная задача (не "общий чат")
- [ ] Задеплоено и открывается по URL
- [ ] README с инструкцией запуска за 3 минуты
```

- [ ] **Step 3: Создать `projects/01-ai-assistant/SCOPE.md`**:

```markdown
# Scope

## Входит в MVP

- Один тип запроса/задачи
- Базовый UI (не нужно красиво, нужно работать)
- Интеграция с DeepSeek API
- Деплой

## НЕ входит в MVP

- Авторизация пользователей
- История чатов (если не нужна для задачи)
- Красивый дизайн
- Мобильная адаптация
- Несколько разных задач в одном приложении

## Stretch Goals (только если MVP готов)

- [ ] История диалога
- [ ] Возможность загрузить файл/документ как контекст
- [ ] Выбор модели (deepseek-chat vs deepseek-coder)
- [ ] Экспорт ответа в Markdown/PDF
```

- [ ] **Step 4: Создать `projects/01-ai-assistant/EVAL.md`**:

```markdown
# Критерии оценки

| Критерий | Вес | Что смотрим |
|---|---|---|
| Деплой работает | 30% | Открывается по URL, отвечает на запросы |
| Решает заявленную задачу | 20% | Проверяем реальным кейсом |
| Презентация | 20% | Понятно объяснили зачем это нужно |
| Код | 10% | Читаемо, без очевидного мусора |
| Git процесс | 10% | Есть ветки, PR, осмысленные коммиты |
| Product thinking | 10% | Почему именно такой scope? |
```

- [ ] **Step 5: Создать `projects/01-ai-assistant/starter/docker-compose.yml`**:

```yaml
# Стартовый шаблон — использует готовые публичные образы для демонстрации структуры.
# Команда заменит образы на свои при разработке.
services:
  backend:
    image: python:3.12-slim   # замените на свой образ: ghcr.io/lamp-labs2026/team-N-backend
    working_dir: /app
    command: sh -c "pip install fastapi uvicorn openai && uvicorn main:app --host 0.0.0.0 --port 8000"
    ports:
      - "8000:8000"
    env_file: .env
    restart: unless-stopped

  frontend:
    image: node:20-alpine      # замените на свой образ
    working_dir: /app
    command: sh -c "npm install && npm run dev"
    ports:
      - "3000:3000"
    environment:
      - BACKEND_URL=http://backend:8000
    depends_on:
      - backend
    restart: unless-stopped
```

> **Важно:** этот `docker-compose.yml` — шаблон структуры, не готовый к запуску. Команда добавит свой код и Dockerfile. Для онбординг-проверки студенту достаточно убедиться что файл существует и структура понятна — фактический `docker compose up` делается после написания первого кода.

И `projects/01-ai-assistant/starter/.env.example`:

```env
AI_PROXY_URL=https://ai.lamplab.ru/v1
AI_API_KEY=sk-team-your-key-here
```

- [ ] **Step 6: Создать полную структуру для проектов 02–04**

Для каждого создать: `README.md`, `MVP.md`, `SCOPE.md`, `EVAL.md`, `starter/docker-compose.yml`, `starter/.env.example`, `starter/README.md`.

**`projects/02-mini-dashboard/`** — дашборд с данными:

`README.md`: Создайте дашборд, который тянет реальные данные из публичного API (погода, GitHub stats, курсы валют) и красиво отображает. Стек: Next.js + Recharts или React + Chart.js.

`MVP.md`:
```markdown
- [ ] Минимум 2 виджета с реальными данными из внешнего API
- [ ] Данные обновляются (хотя бы по кнопке)
- [ ] Задеплоено и открывается по URL
- [ ] README с инструкцией запуска
```

`SCOPE.md`:
```markdown
## Входит в MVP
- Чтение данных из 1-2 публичных API
- Визуализация (таблица или график)
- Деплой

## НЕ входит
- Авторизация
- Запись/хранение данных
- Собственный backend (можно напрямую из фронта)

## Stretch Goals
- [ ] Автообновление данных (polling/websocket)
- [ ] Возможность выбрать период/фильтр
- [ ] Экспорт в CSV
```

`EVAL.md`: (скопировать из `01-ai-assistant/EVAL.md` — критерии одинаковые)

`starter/docker-compose.yml`: (аналогичен проекту 01, но только frontend-сервис — backend не нужен)
```yaml
services:
  frontend:
    image: node:20-alpine
    working_dir: /app
    command: sh -c "npm install && npm run dev"
    ports:
      - "3000:3000"
    env_file: .env
    restart: unless-stopped
```

`starter/.env.example`: `API_BASE_URL=https://api.example.com`
`starter/README.md`: "Стартер для дашборда. Замените образ на свой и добавьте код."

---

**`projects/03-automation-bot/`** — Telegram-бот:

`README.md`: Создайте Telegram-бота, который автоматизирует одну полезную задачу. Примеры: напоминания, парсинг новостей, AI-ответы на вопросы. Стек: grammY (TypeScript) или python-telegram-bot.

`MVP.md`:
```markdown
- [ ] Бот запущен и отвечает на /start
- [ ] 2-3 команды, решающие заявленную задачу
- [ ] Задеплоен (бот работает 24/7, не только локально)
- [ ] README с описанием команд
```

`SCOPE.md`:
```markdown
## Входит
- Telegram bot API
- Одна полезная функция (не "всё подряд")
- Деплой через docker

## НЕ входит
- Веб-интерфейс
- База данных (если не нужна для функции)
- Сложная логика состояний

## Stretch Goals
- [ ] Inline keyboard с красивым UX
- [ ] Сохранение пользовательских настроек в DB
- [ ] Интеграция с AI (DeepSeek API)
```

`EVAL.md`: (скопировать из `01-ai-assistant/EVAL.md`)

`starter/docker-compose.yml`:
```yaml
services:
  bot:
    image: node:20-alpine
    working_dir: /app
    command: sh -c "npm install && node index.js"
    env_file: .env
    restart: unless-stopped
```

`starter/.env.example`: `TELEGRAM_BOT_TOKEN=your-token-here`
`starter/README.md`: "Стартер для Telegram-бота. Замените команду на свой entry point."

---

**`projects/04-dev-tool/`** — утилита для разработчиков:

`README.md`: Создайте инструмент, который решает конкретную боль разработчика. Примеры: генератор документации, code formatter, конвертер форматов, lint-checker. Стек: на выбор команды.

`MVP.md`:
```markdown
- [ ] Инструмент принимает input (файл, текст, URL)
- [ ] Возвращает полезный output
- [ ] Доступен через веб-UI или API endpoint
- [ ] Задеплоен по URL
- [ ] README с примером использования
```

`SCOPE.md`:
```markdown
## Входит
- Одна чёткая функция
- Простой UI или API
- Деплой

## НЕ входит
- Авторизация
- Несколько несвязанных функций
- "Красота" интерфейса

## Stretch Goals
- [ ] CLI-версия инструмента
- [ ] Поддержка нескольких форматов input
- [ ] AI-powered suggestions
```

`EVAL.md`: (скопировать из `01-ai-assistant/EVAL.md`)
`starter/docker-compose.yml`: (аналогичен проекту 01)
`starter/.env.example`: пустой с комментарием `# добавьте нужные переменные`
`starter/README.md`: "Стартер для dev-инструмента."

- [ ] **Step 7: Commit**

```bash
git add projects/
git commit -m "feat: add 4 project templates with MVP, SCOPE, EVAL, starter"
```

---

## Task 5: Infrastructure scripts

**Files:** `infra/`

- [ ] **Step 1: Создать `infra/ssh/setup-vps.sh`**:

```bash
#!/usr/bin/env bash
# Запуск: ./setup-vps.sh team-alpha team-beta team-gamma
# Создаёт unix-юзеров для каждой команды, выводит JSON с паролями

set -euo pipefail

YEAR="26"
# Накапливаем данные в файл — безопасно к именам с любыми символами
TMPFILE=$(mktemp)
echo "[]" > "$TMPFILE"

for TEAM_NAME in "$@"; do
  USERNAME="camp${YEAR}-${TEAM_NAME}"
  PASSWORD=$(openssl rand -base64 12 | tr -d '/+=' | head -c 16)

  if id "$USERNAME" &>/dev/null; then
    echo "User $USERNAME already exists, skipping creation" >&2
  else
    useradd -m -s /bin/bash "$USERNAME"
    echo "$USERNAME:$PASSWORD" | chpasswd
    chmod 700 "/home/$USERNAME"
    echo "Created user $USERNAME" >&2
  fi

  # Безопасное добавление через python с аргументами (без shell-интерполяции в JSON)
  python3 - "$TMPFILE" "$TEAM_NAME" "$USERNAME" "$PASSWORD" <<'PYEOF'
import sys, json
tmpfile, team, user, pwd = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
with open(tmpfile) as f: data = json.load(f)
data.append({"teamName": team, "vpsUser": user, "vpsPassword": pwd})
with open(tmpfile, 'w') as f: json.dump(data, f, indent=2)
PYEOF
done

cat "$TMPFILE"
rm "$TMPFILE"
```

- [ ] **Step 2: Создать `infra/ssh/teardown-vps.sh`**:

```bash
#!/usr/bin/env bash
# Запуск: ./teardown-vps.sh team-alpha team-beta team-gamma
# Удаляет юзеров после окончания практики

set -euo pipefail

YEAR="26"

for TEAM_NAME in "$@"; do
  USERNAME="camp${YEAR}-${TEAM_NAME}"
  if id "$USERNAME" &>/dev/null; then
    userdel -r "$USERNAME" 2>/dev/null || true
    echo "Deleted user $USERNAME"
  else
    echo "User $USERNAME not found, skipping"
  fi
done

echo "Done. Remaining tasks:"
echo "  1. Revoke AI proxy tokens for each team in CLIProxyAPI admin"
echo "  2. Remove team repos from lamp-labs2026 org (or archive them)"
echo "  3. Remove team members from lamp-labs2026 org"
echo "  4. Update Team records in bot DB (set notifiedAt, clear tokens)"
```

- [ ] **Step 3: Создать `infra/runbook.md`**:

```markdown
# Runbook: Организатор

## За 48 часов до старта

- [ ] GitHub org `lamp-labs2026` создана, все организаторы добавлены как Owner
- [ ] VPS заказан/готов, SSH доступ проверен
- [ ] CLIProxyAPI развёрнут, management API работает
- [ ] Coolify настроен, организаторы имеют доступ
- [ ] Бот запущен и отвечает на `/start`
- [ ] Knowledge Base задеплоена (`lamp-labs2026.github.io/camp` открывается)

## День 0 (накануне)

- [ ] Список студентов финализирован в боте (Заявки → все зарегистрированы)
- [ ] Команды сформированы в админке (Teams → AI-подсказка → ручная корректировка)
- [ ] Для каждой команды заполнены: `accessToken`, `githubRepo`, `vpsUser`, `vpsPassword`
- [ ] Репозитории команд созданы в GitHub org со стартером выбранного проекта
- [ ] `setup-vps.sh` выполнен, пароли вставлены в админку
- [ ] Нажата кнопка "Разослать доступы" для каждой команды
- [ ] Проверить что студенты получили сообщения в боте

## День 1

- [ ] Вводная лекция (30 мин): что такое практика, цели, правила
- [ ] Онбординг (45 мин): студенты проходят чеклист самостоятельно
- [ ] Стендап команд: знакомство, выбор scope, первые вопросы
- [ ] Менторы назначены на команды, студенты знают кто их ментор

## День 7 (Checkpoint)

- [ ] Каждая команда делает 5-минутное демо
- [ ] Фиксируются scope-изменения
- [ ] Застрявшие команды получают дополнительное внимание

## День 14 (Demo Day)

- [ ] Каждая команда: 5–7 минут демо + 3 минуты вопросов
- [ ] Оценки выставлены по EVAL.md
- [ ] Ретроспектива через бота запущена
- [ ] Победители/выделившиеся команды отмечены

## После практики (Teardown)

- [ ] `teardown-vps.sh` выполнен
- [ ] AI proxy токены команд аннулированы в CLIProxyAPI
- [ ] Репозитории команд заархивированы (Settings → Archive) или удалены
- [ ] Студенты убраны из GitHub org (или оставлены — на ваше усмотрение)
- [ ] Данные бота сохранены (pg_dump)
```

- [ ] **Step 4: Создать `infra/coolify/deploy-template.yml`** и **`infra/nginx/subdomain-template.conf`**:

`infra/coolify/deploy-template.yml`:
```yaml
# Шаблон для добавления нового проекта команды в Coolify
# Замени TEAM_NAME и PORT
name: camp26-TEAM_NAME
services:
  app:
    image: ghcr.io/lamp-labs2026/TEAM_NAME:latest
    ports:
      - "PORT:PORT"
    env_file: .env
    restart: unless-stopped
```

`infra/nginx/subdomain-template.conf`:
```nginx
# Замени TEAM_NAME и PORT
server {
    listen 80;
    server_name TEAM_NAME.lamplab.ru;

    location / {
        proxy_pass http://localhost:PORT;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

- [ ] **Step 5: Сделать скрипты исполняемыми и создать `infra/README.md`**:

```bash
chmod +x infra/ssh/setup-vps.sh infra/ssh/teardown-vps.sh
```

`infra/README.md`:
```markdown
# Infrastructure

## Порядок действий перед практикой

1. **VPS готов** — SSH доступ проверен
2. **Запустить `ssh/setup-vps.sh`** с именами команд:
   ```bash
   sudo ./ssh/setup-vps.sh team-alpha team-beta team-gamma
   ```
   Скопировать JSON вывод → вставить данные в админку (Teams → каждая команда)
3. **Создать субдомены** по шаблону `nginx/subdomain-template.conf`
4. **Создать проекты в Coolify** по шаблону `coolify/deploy-template.yml`

## После практики

Запустить `ssh/teardown-vps.sh` и пройти чеклист в `runbook.md`.
```

- [ ] **Step 6: Commit**

```bash
git add infra/
git commit -m "feat: add infrastructure scripts, runbook, and deploy templates"
```

---

## Task 6: Финальная проверка

- [ ] **Step 1: Проверить MkDocs локально**

```bash
mkdocs serve
```

Открыть `http://127.0.0.1:8000` и пройтись по всем разделам. Убедиться что нет broken links.

- [ ] **Step 2: Проверить структуру проектов**

```bash
find projects/ -name "*.md" | sort
find projects/ -name "*.yml" | sort
```

Убедиться что все 4 проекта имеют: README.md, MVP.md, SCOPE.md, EVAL.md, starter/docker-compose.yml, starter/.env.example.

- [ ] **Step 3: Проверить скрипты**

```bash
bash -n infra/ssh/setup-vps.sh    # синтаксис без запуска
bash -n infra/ssh/teardown-vps.sh
```

- [ ] **Step 4: Final commit**

```bash
git add -A
git commit -m "chore: final review and cleanup"
```
