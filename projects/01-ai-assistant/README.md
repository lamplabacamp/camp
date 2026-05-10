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
# Вписать AI_API_KEY из /status в боте
# Добавьте свой код в starter/
docker compose -f starter/docker-compose.yml up -d
```
