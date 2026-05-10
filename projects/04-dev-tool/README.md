# Проект: Dev Tool

Создайте инструмент, который решает конкретную боль разработчика.

## Примеры идей

- Генератор документации из кода (парсит комментарии → Markdown)
- Конвертер форматов (CSV → JSON, XML → JSON)
- Lint-checker с подробными объяснениями (через AI)
- Диффер конфигурационных файлов

## Рекомендуемый стек

**Backend:** FastAPI (Python) или Node.js/Express
**UI:** простой HTML-форм или Swagger UI (FastAPI даёт из коробки)
**Deploy:** Docker Compose + Coolify

## Быстрый старт

```bash
cp starter/.env.example starter/.env
docker compose -f starter/docker-compose.yml up -d
```
