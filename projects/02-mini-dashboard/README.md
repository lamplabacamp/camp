# Проект: Мини-дашборд

Создайте дашборд, который тянет реальные данные из публичного API и красиво отображает.

## Примеры идей

- Погода + прогноз для нескольких городов
- GitHub stats вашей команды (коммиты, PR)
- Курсы валют с историей
- COVID/новости/crypto — любые открытые данные

## Рекомендуемый стек

**Frontend:** Next.js + Recharts или React + Chart.js
**API:** публичные — OpenWeatherMap, GitHub API, exchangerate.host
**Deploy:** Docker Compose + Coolify

## Быстрый старт

```bash
cp starter/.env.example starter/.env
docker compose -f starter/docker-compose.yml up -d
```
