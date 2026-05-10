# LemLabs Camp 2026 — Design Spec

**Дата:** 2026-05-10  
**Статус:** Approved  
**Старт практики:** ~2026-05-24

---

## Контекст

LemLabs проводит практику для студентов 3-го курса ФПМиК в третий раз. ~30 участников, 2 недели, 2–3 ментора. Главные боли прошлых запусков:

1. **Разрыв в уровнях** — 50% почти без опыта, 20% средние, 30% сильные
2. **Нет самообслуживания** — менторы объясняют Git/SSH/Docker по кругу
3. **Размытый финиш** — команды не понимали, что именно нужно сдать

---

## Общая архитектура

Два репозитория с чёткими ролями:

```
lamplabscampbot/     ← студенческий хаб (уже существует, расширяем)
camp/                ← операционный хаб (этот репо, создаём с нуля)
```

### Путь студента

```
Telegram бот
  → Регистрация (имя, группа, GitHub, уровень, направление)
  → Ожидание назначения в команду (организаторы в админке)
  → Бот присылает автоматически:
       • GitHub invite в lamp-labs2026
       • API ключ команды для AI прокси
       • SSH-инструкцию к VPS
       • Ссылку на Knowledge Base
  → Студент идёт в Knowledge Base, берёт шаблон проекта, работает
```

### GitHub org

```
lamp-labs2026/
  camp/           ← этот репо (организаторы)
  team-1/         ← репо команды 1
  team-2/         ← репо команды 2
  ...
```

---

## Модуль 1 — Расширение бота (lamplabscampbot)

### 1.1 Новые поля регистрации

Добавить в flow регистрации после существующих вопросов:
- **GitHub username** — текстом
- **Уровень опыта** — inline кнопки:
  - "Только начинаю" → `BEGINNER`
  - "Разбираюсь в одном домене" → `MID`
  - "Уверенный боец" → `STRONG`

### 1.2 Изменения схемы БД

```prisma
model Application {
  // существующие поля без изменений
  githubUsername String?
  skillLevel     SkillLevel @default(BEGINNER)
  teamId         Int?
  team           Team?      @relation(fields: [teamId], references: [id])
}

enum SkillLevel {
  BEGINNER
  MID
  STRONG
}

model Team {
  id           Int           @id @default(autoincrement())
  name         String        // "Team Alpha"
  projectSlug  String?       // "01-ai-assistant" — ссылка на папку в camp/projects/, не FK
  members      Application[]
  accessToken  String?       // AI proxy ключ команды
  githubRepo   String?       // lamp-labs2026/team-alpha
  vpsUser      String?       // unix-юзер на VPS, например "team-alpha"
  vpsPassword  String?       // временный пароль, генерируется setup-vps.sh, хранится в БД
  notifiedAt   DateTime?     // когда была разослана раздача доступов (защита от повторной рассылки)
  createdAt    DateTime      @default(now())
}
```

### 1.3 Новая страница админки — Teams

- Таблица всех заявок: имя / группа / уровень / направление / GitHub
- Кнопка **"AI-подсказка"**:
  - Делает POST к DeepSeek/Claude с JSON-списком студентов (id, skillLevel, direction)
  - Получает обратно JSON: `[{ teamName, members: [applicationId] }]`
  - Отображает результат как редактируемую таблицу распределения (drag-and-drop или dropdown)
  - Организатор корректирует вручную и сохраняет командным кнопкой
- Кнопка **"Разослать доступы"**:
  - Активна только если `team.notifiedAt` равен null
  - При повторном нажатии (если `notifiedAt` уже заполнен) — показывает предупреждение с датой прошлой рассылки и требует явного подтверждения
  - После рассылки ставит `notifiedAt = now()` и блокирует кнопку

### 1.4 Бот — раздача доступов

После нажатия "Разослать доступы" каждый студент получает в личку:

```
🎉 Вы в команде Team Alpha!

📁 GitHub репо: github.com/lamp-labs2026/team-alpha
   (приглашение уже отправлено на ваш GitHub)

🤖 AI доступ:
   Endpoint: https://ai.lamplab.ru/v1
   API Key: sk-team-alpha-xxxxxxxx
   Совместим с OpenAI SDK

🖥 VPS: ssh {{vpsUser}}@95.x.x.x
   Пароль: {{vpsPassword}}

📚 Материалы: https://lamp-labs2026.github.io/camp

Удачи! 🚀
```

---

## Модуль 2 — Knowledge Base (camp/docs/)

Публикуется как GitHub Pages → `lamp-labs2026.github.io/camp`

### Структура

```
docs/
├── index.md              ← главная: что такое практика, как начать
├── git/
│   ├── basics.md         ← clone, add, commit, push, branch
│   ├── workflow.md       ← feature branch → PR → merge
│   └── cheatsheet.md     ← шпаргалка одной страницей
├── ssh/
│   ├── connect.md        ← подключение к VPS (Windows/Mac/Linux)
│   └── basics.md         ← что такое SSH и зачем
├── docker/
│   ├── basics.md         ← что такое контейнер и зачем
│   └── compose.md        ← docker-compose up/down/logs
├── llm/
│   ├── how-to-use.md     ← как правильно работать с AI
│   ├── prompts.md        ← примеры хороших промптов для разработки
│   └── pitfalls.md       ← как не сломать проект AI-агентом
├── practice/
│   ├── rules.md          ← правила, дедлайны, ожидания
│   ├── demo-format.md    ← что показывать на финальном демо
│   ├── evaluation.md     ← критерии оценки с весами
│   └── daily-sync.md     ← формат ежедневного синка
└── faq.md                ← частые вопросы
```

### Принципы контента

- Пишется с помощью AI (DeepSeek/Claude), затем правится организаторами
- Хранится в git — не теряется, версионируется
- Каждый документ: короткий, с примерами, без воды
- Уровень языка: понятен BEGINNER-студенту

---

## Модуль 3 — Project Templates (camp/projects/)

3–4 проекта с одинаковой структурой.

### Структура каждого проекта

```
projects/
├── 01-ai-assistant/
├── 02-mini-dashboard/
├── 03-automation-bot/
└── 04-dev-tool/

Каждая папка:
  README.md    ← описание проекта + стек + быстрый старт
  MVP.md       ← список конкретных deliverables ("что нужно сдать")
  SCOPE.md     ← технические ограничения: что входит и что явно НЕ входит в MVP
  EVAL.md      ← критерии оценки с весами
  starter/     ← минимальный рабочий шаблон
    docker-compose.yml
    .env.example
    README.md
```

> **Разница MVP.md vs SCOPE.md:** `MVP.md` отвечает на вопрос "что сдаём" (список фич/экранов/endpoint'ов), `SCOPE.md` отвечает на вопрос "что НЕ делаем" (явные исключения, чтобы команды не тратили время на лишнее).

### Критерии оценки (общие для всех проектов)

| Критерий | Вес |
|---|---|
| Working MVP задеплоен и открывается по URL | 30% |
| Командная работа и git-история | 20% |
| Презентация и demo | 20% |
| Product thinking (scope, решение задачи) | 20% |
| Код и архитектура | 10% |

---

## Модуль 4 — AI Прокси

Используется готовый **CLIProxyAPI** (`github.com/router-for-me/CLIProxyAPI`) — уже развёрнут.

- Поддерживает DeepSeek, Claude, Gemini, OpenAI через единый OpenAI-совместимый endpoint
- Для каждой команды создаётся отдельный ключ с квотой
- Ключи хранятся в БД бота, рассылаются автоматически при назначении команды
- Endpoint: `https://ai.lamplab.ru/v1` (или аналогичный)

---

## Модуль 5 — Инфраструктура (camp/infra/)

```
infra/
├── coolify/
│   └── deploy-template.yml      ← шаблон деплоя для команды
├── nginx/
│   └── subdomain-template.conf  ← team-N.lamplab.ru
└── ssh/
    └── setup-vps.sh             ← скрипт создания юзеров на VPS
```

Каждая команда получает:
- Поддомен `team-N.lamplab.ru`
- Namespace в Coolify
- SSH-доступ к VPS (отдельный unix-юзер)

**`setup-vps.sh`** — запускается организатором вручную до раздачи доступов:
1. Принимает список команд (имя, юзер)
2. Создаёт unix-юзеров на VPS
3. Генерирует временные пароли
4. Выводит JSON: `[{ teamName, vpsUser, vpsPassword }]`
5. Организатор вставляет эти данные в поля `Team.vpsUser` / `Team.vpsPassword` в админке
6. После этого кнопка "Разослать доступы" становится доступной

> **Зависимость:** `setup-vps.sh` должен быть готов и выполнен **до** активации кнопки рассылки. Приоритет инфраструктуры повышается до 🔴 в части SSH-скрипта.

---

## Приоритеты на 2 недели до старта

| Приоритет | Что | Где |
|---|---|---|
| 🔴 1 | Расширение регистрации (GitHub + skillLevel) | lamplabscampbot |
| 🔴 2 | Team модель в БД + страница Teams в админке | lamplabscampbot |
| 🔴 3 | Раздача доступов через бота | lamplabscampbot |
| 🔴 4 | Knowledge Base — Git, SSH, LLM, правила практики | camp/docs |
| 🟡 5 | Project Templates — 3-4 проекта с MVP.md + EVAL.md | camp/projects |
| 🟡 6 | GitHub Pages настройка | camp |
| 🟢 7 | Инфраструктурные шаблоны | camp/infra |
