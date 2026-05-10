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

!!! warning "Осторожно: необратимая операция"
    `git checkout -- .` безвозвратно удалит все незакоммиченные изменения.
    Перед этим убедись что данные не нужны. Эту команду нельзя отменить.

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
