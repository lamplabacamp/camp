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
