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
docker ps    # подробнее о Docker → [Docker основы](../docker/basics.md)

# Посмотри логи
docker logs <container-name>
```
