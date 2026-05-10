# Как работать с AI

У вас есть доступ к AI через командный API-ключ (`/status` в боте).

## Золотые правила

1. **AI — ускоритель, не замена мышлению.** Прочитай код который сгенерировал AI.
2. **Итерируй.** Первый ответ почти никогда не идеален — уточняй.
3. **Давай контекст.** Чем больше AI знает о задаче, тем лучше ответ.
4. **Проверяй.** AI уверенно пишет неверный код. Тестируй.

## Установка

=== "Python"

    ```bash
    pip install openai
    ```

=== "TypeScript"

    ```bash
    npm install openai
    ```

## Как подключиться

=== "Python"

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

=== "TypeScript"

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
    console.log(response.choices[0].message.content);
    ```

## Следи за квотой

```
/quota  ← команда в боте покажет сколько токенов осталось
```
