# Проект: Telegram-бот автоматизации

Создайте Telegram-бота, который автоматизирует одну полезную задачу.

## Примеры идей

- Бот-напоминалка (пользователь ставит задачи с дедлайнами)
- Парсер новостей по теме с ежедневной рассылкой
- AI-ответчик на вопросы по загруженному документу
- Бот для учёта личных расходов

## Рекомендуемый стек

**TypeScript:** grammY + Node.js
**Python:** python-telegram-bot или aiogram
**Deploy:** Docker Compose + Coolify

## Быстрый старт

```bash
cp starter/.env.example starter/.env
# Создайте бота через @BotFather, вставьте токен
docker compose -f starter/docker-compose.yml up -d
```
