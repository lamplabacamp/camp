# Чеклист онбординга (День 1)

Выполни все пункты в первый день. Если что-то не работает — напиши `/chat` в боте.

## Шаг 1: Telegram-бот

- [ ] Зарегистрировался в боте (`/register`)
- [ ] Получил сообщение с доступами (если нет — напиши организатору)
- [ ] Написал `/status` — получил карточку с реквизитами

## Шаг 2: GitHub

- [ ] Принял приглашение в org `lamplabacamp` (проверь email)
- [ ] Видишь репозиторий своей команды `lamplabacamp/team-N`
- [ ] Склонировал репо локально:
  ```bash
  git clone https://github.com/lamplabacamp/<your-team-repo>
  ```

## Шаг 3: VPS

- [ ] Подключился по SSH (инструкция → [SSH подключение](../ssh/connect.md))
- [ ] Поменял пароль (`passwd`)
- [ ] Запустил `docker ps` — видишь список контейнеров

## Шаг 4: Стартер

- [ ] В репозитории есть папка `starter/`
- [ ] Скопировал `.env`:
  ```bash
  cp starter/.env.example starter/.env
  ```
- [ ] Открыл `starter/.env` и вставил AI_API_KEY из `/status`

## Шаг 5: AI-доступ

- [ ] Проверил доступ к AI:
  ```bash
  curl https://ai.lamplab.ru/v1/models \
    -H "Authorization: Bearer sk-your-key"
  ```
  (свой ключ из `/status`)

✅ **Все пункты выполнены? Можно начинать строить!**
