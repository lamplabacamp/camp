# Lamp Labs Bot Extensions — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Extend `lamplabscampbot` with team management, skill-level registration, automatic access distribution, /status, /quota, and onboarding verification.

**Architecture:** New `Team` model in Prisma ties applications to teams. Admin triggers notify via BullMQ queue (same pattern as broadcasts). Bot picks up the job and sends each member their credentials. `/status` and `/quota` are simple bot commands reading from DB and CLIProxyAPI respectively. Onboarding verification is a delayed BullMQ job (30 min after notify).

**Tech Stack:** Node.js + TypeScript + grammY + Next.js 15 App Router + Prisma + PostgreSQL + Redis/BullMQ + vitest (new, for service layer only)

**Working directory:** `/Users/igorkuzminykh/work/lamplabscampbot`

---

## File Map

| File | Action | What it does |
|---|---|---|
| `packages/db/prisma/schema.prisma` | Modify | Add `SkillLevel` enum, `Team` model, new fields on `Application` |
| `packages/db/prisma/migrations/…` | Auto-gen | `pnpm db:migrate` creates this |
| `apps/bot/src/env.ts` | Modify | Add `AI_PROXY_URL`, `AI_PROXY_MGMT_SECRET`, `GITHUB_TOKEN` |
| `apps/bot/src/handlers/register.ts` | Modify | Add GitHub username + skill level steps |
| `apps/bot/src/handlers/status.ts` | Create | `/status` command handler |
| `apps/bot/src/handlers/quota.ts` | Create | `/quota` command handler |
| `apps/bot/src/services/notify.ts` | Create | Build and send access message to one user |
| `apps/bot/src/services/team-worker.ts` | Create | BullMQ worker: handles `team-notify` and `team-onboarding` jobs |
| `apps/bot/src/index.ts` | Modify | Register `/status`, `/quota`, start team-worker |
| `apps/admin/src/lib/queue.ts` | Modify | Export `teamQueue` alongside `broadcastQueue` |
| `apps/admin/src/app/(app)/teams/page.tsx` | Create | Teams list + assign members UI |
| `apps/admin/src/app/(app)/teams/actions.ts` | Create | Server actions: saveTeam, notifyTeam, suggestTeams |
| `apps/admin/src/app/(app)/teams/[id]/page.tsx` | Create | Single team detail + members table + onboarding status |
| `apps/admin/src/components/sidebar.tsx` | Modify | Add Teams nav item |
| `.env.example` | Modify | Add new env vars |
| `apps/bot/src/services/notify.test.ts` | Create | Unit test for message builder |

---

## Task 1: DB Schema — Team model + Application fields

**Files:**
- Modify: `packages/db/prisma/schema.prisma`

- [ ] **Step 1: Edit schema** — добавить в конец файла `schema.prisma`:

```prisma
enum SkillLevel {
  BEGINNER
  MID
  STRONG
}

model Team {
  id           Int           @id @default(autoincrement())
  name         String
  projectSlug  String?
  members      Application[]
  accessToken  String?
  githubRepo   String?
  vpsUser      String?
  vpsPassword  String?
  notifiedAt   DateTime?
  createdAt    DateTime      @default(now())
}
```

И добавить поля в существующую модель `Application` (после строки `expectations`):

```prisma
  githubUsername       String?
  skillLevel           SkillLevel @default(BEGINNER)
  teamId               Int?
  team                 Team?      @relation(fields: [teamId], references: [id])
  onboardingGithub     Boolean    @default(false)
  onboardingVps        Boolean    @default(false)
  onboardingKb         Boolean    @default(false)
```

- [ ] **Step 2: Создать и применить миграцию**

```bash
pnpm db:migrate
# When prompted for name: "add_team_and_skill_level"
```

Ожидаем: `✔ Database migrated` без ошибок.

- [ ] **Step 3: Регенерировать Prisma client**

```bash
pnpm db:generate
```

- [ ] **Step 4: Commit**

```bash
git add packages/db/prisma/
git commit -m "feat(db): add Team model, SkillLevel enum, onboarding fields"
```

---

## Task 2: Bot env — новые переменные окружения

**Files:**
- Modify: `apps/bot/src/env.ts`
- Modify: `.env.example`

- [ ] **Step 1: Обновить `env.ts`** — добавить после `DATABASE_URL`:

```typescript
  AI_PROXY_URL: process.env.AI_PROXY_URL ?? '',
  AI_PROXY_MGMT_SECRET: process.env.AI_PROXY_MGMT_SECRET ?? '',
  GITHUB_TOKEN: process.env.GITHUB_TOKEN ?? '',
  REDIS_URL: process.env.REDIS_URL ?? 'redis://localhost:6379',
  VPS_HOST: process.env.VPS_HOST ?? '',

```

- [ ] **Step 2: Также обновить вызов `startBroadcastWorker` в `apps/bot/src/index.ts`** — заменить `process.env.REDIS_URL ?? 'redis://localhost:6379'` на `env.REDIS_URL` для консистентности.

- [ ] **Step 3: Обновить `.env.example`** — добавить в секцию Redis:

```env
# AI Proxy (CLIProxyAPI)
AI_PROXY_URL=https://ai.lamplab.ru/v1
AI_PROXY_MGMT_SECRET=your-mgmt-secret

# GitHub (для приглашений в org)
GITHUB_TOKEN=ghp_your_token_here

# VPS
VPS_HOST=95.x.x.x
```

- [ ] **Step 3: Commit**

```bash
git add apps/bot/src/env.ts .env.example
git commit -m "feat(bot): add env vars for AI proxy, GitHub, VPS"
```

---

## Task 3: Bot registration — GitHub + skill level

**Files:**
- Modify: `apps/bot/src/handlers/register.ts`

Регистрация уже собирает: fullName, groupName, directionId, expectations.
Добавляем два шага: GitHub username и уровень навыков.

- [ ] **Step 1: Добавить вопрос про GitHub** — вставить после `const expectations = await askText(...)` и перед блоком `prisma.application.create`:

```typescript
const githubUsername = await askText(
  conversation,
  ctx,
  'register_ask_github',
  'Введите ваш GitHub username (например: octocat):',
);

// Выбор уровня
const skillPrompt = await conversation.external(() => getFlow('register_ask_skill'));
const skillKb = buildInlineKeyboard([
  [{ text: '🌱 Только начинаю', callback: 'register:skill:BEGINNER' }],
  [{ text: '⚡ Разбираюсь в одном домене', callback: 'register:skill:MID' }],
  [{ text: '🔥 Уверенный боец', callback: 'register:skill:STRONG' }],
]);
await ctx.reply(skillPrompt?.body ?? 'Оцените ваш уровень опыта в разработке:', { reply_markup: skillKb });

const skillAnswer = await conversation.waitFor('callback_query:data');
const skillData = skillAnswer.callbackQuery.data;
const skillMatch = skillData.match(/^register:skill:(BEGINNER|MID|STRONG)$/);
if (!skillMatch) {
  await ctx.reply('Не понял выбор. Попробуйте /start заново.');
  return;
}
const skillLevel = skillMatch[1] as 'BEGINNER' | 'MID' | 'STRONG';
await skillAnswer.answerCallbackQuery({ text: 'Записал!' });
```

- [ ] **Step 2: Добавить поля в `prisma.application.create`** — обновить `data`:

```typescript
data: {
  userId: BigInt(userId),
  fullName,
  groupName,
  directionId,
  expectations,
  githubUsername,
  skillLevel,
},
```

- [ ] **Step 3: Добавить `register:skill:` в обработчик callbacks** в `apps/bot/src/index.ts` — в секции `callback_query:data` добавить проверку:

```typescript
if (data.startsWith('register:dir:') || data.startsWith('register:skill:')) return next();
```

- [ ] **Step 4: Запустить бота локально и проверить флоу вручную**

```bash
pnpm bot:dev
```

Зайти в бота, написать `/register`, пройти все шаги до конца. В Prisma Studio проверить что `githubUsername` и `skillLevel` записались:

```bash
pnpm db:studio
```

- [ ] **Step 5: Commit**

```bash
git add apps/bot/src/handlers/register.ts apps/bot/src/index.ts
git commit -m "feat(bot): add GitHub username + skill level to registration flow"
```

---

## Task 4: vitest setup + notify service test

**Files:**
- Create: `apps/bot/package.json` — добавить vitest
- Create: `apps/bot/src/services/notify.ts`
- Create: `apps/bot/src/services/notify.test.ts`

Сервис `notify.ts` строит текст сообщения для студента по данным команды — это чистая функция, легко тестируемая.

- [ ] **Step 1: Добавить vitest в bot** — в `apps/bot/package.json` добавить в `devDependencies`:

```json
"vitest": "^2.0.0"
```

И добавить script:

```json
"test": "vitest run"
```

- [ ] **Step 2: Установить**

```bash
pnpm install
```

- [ ] **Step 3: Написать тест** — создать `apps/bot/src/services/notify.test.ts`:

```typescript
import { describe, it, expect } from 'vitest';
import { buildNotifyMessage } from './notify.js';

describe('buildNotifyMessage', () => {
  const team = {
    name: 'Team Alpha',
    githubRepo: 'lamp-labs2026/team-alpha',
    accessToken: 'sk-team-alpha-abc123',
    vpsUser: 'camp26-team-alpha',
    vpsPassword: 'p@ssw0rd',
  };
  const proxyUrl = 'https://ai.lamplab.ru/v1';
  const vpsHost = '95.1.2.3';
  const kbUrl = 'https://lamp-labs2026.github.io/camp';

  it('contains team name', () => {
    const msg = buildNotifyMessage(team, proxyUrl, vpsHost, kbUrl);
    expect(msg).toContain('Team Alpha');
  });

  it('contains github repo', () => {
    const msg = buildNotifyMessage(team, proxyUrl, vpsHost, kbUrl);
    expect(msg).toContain('lamp-labs2026/team-alpha');
  });

  it('contains access token', () => {
    const msg = buildNotifyMessage(team, proxyUrl, vpsHost, kbUrl);
    expect(msg).toContain('sk-team-alpha-abc123');
  });

  it('contains VPS credentials', () => {
    const msg = buildNotifyMessage(team, proxyUrl, vpsHost, kbUrl);
    expect(msg).toContain('camp26-team-alpha');
    expect(msg).toContain('p@ssw0rd');
  });

  it('contains KB link', () => {
    const msg = buildNotifyMessage(team, proxyUrl, vpsHost, kbUrl);
    expect(msg).toContain(kbUrl);
  });

  it('omits VPS section if vpsUser is null', () => {
    const msg = buildNotifyMessage({ ...team, vpsUser: null, vpsPassword: null }, proxyUrl, vpsHost, kbUrl);
    expect(msg).not.toContain('ssh');
  });
});
```

- [ ] **Step 4: Запустить — убедиться что тесты FAIL (функция ещё не создана)**

```bash
cd apps/bot && pnpm test
```

Ожидаем: `Cannot find module './notify.js'`

- [ ] **Step 5: Создать `apps/bot/src/services/notify.ts`**:

```typescript
interface TeamForNotify {
  name: string;
  githubRepo: string | null;
  accessToken: string | null;
  vpsUser: string | null;
  vpsPassword: string | null;
}

export function buildNotifyMessage(
  team: TeamForNotify,
  proxyUrl: string,
  vpsHost: string,
  kbUrl: string,
): string {
  const lines: string[] = [
    `🎉 Вы в команде <b>${team.name}</b>!\n`,
  ];

  if (team.githubRepo) {
    lines.push(
      `📁 <b>GitHub репо:</b>`,
      `github.com/${team.githubRepo}`,
      `(приглашение уже отправлено на ваш GitHub)\n`,
    );
  }

  if (team.accessToken && proxyUrl) {
    lines.push(
      `🤖 <b>AI доступ:</b>`,
      `Endpoint: <code>${proxyUrl}</code>`,
      `API Key: <code>${team.accessToken}</code>`,
      `Совместим с OpenAI SDK\n`,
    );
  }

  if (team.vpsUser && team.vpsPassword && vpsHost) {
    lines.push(
      `🖥 <b>VPS:</b>`,
      `<code>ssh ${team.vpsUser}@${vpsHost}</code>`,
      `Пароль: <code>${team.vpsPassword}</code>\n`,
    );
  }

  lines.push(`📚 <b>Материалы:</b> ${kbUrl}\n`, `Удачи! 🚀`);

  return lines.join('\n');
}
```

- [ ] **Step 6: Запустить тесты — убедиться что PASS**

```bash
cd apps/bot && pnpm test
```

Ожидаем: 6 passed.

- [ ] **Step 7: Commit**

```bash
git add apps/bot/package.json apps/bot/src/services/notify.ts apps/bot/src/services/notify.test.ts
git commit -m "feat(bot): add notify message builder with tests"
```

---

## Task 5: Team worker — BullMQ jobs для notify и onboarding

**Files:**
- Modify: `apps/admin/src/lib/queue.ts`
- Create: `apps/bot/src/services/team-worker.ts`
- Modify: `apps/bot/src/index.ts`

Паттерн точно такой же, как в broadcast-worker. Два типа джобов:
- `team-notify` — разослать доступы членам команды
- `team-onboarding` — через 30 мин после notify проверить онбординг

- [ ] **Step 1: Добавить `teamQueue` в `apps/admin/src/lib/queue.ts`** — в конец файла:

```typescript
export const teamQueue: Queue =
  globalForQueue.teamQueue ?? new Queue('teams', { connection });

export type TeamJobData =
  | { type: 'notify'; teamId: number }
  | { type: 'onboarding'; teamId: number };

declare global {
  // eslint-disable-next-line no-var
  var teamQueue: Queue | undefined;
}
if (process.env.NODE_ENV !== 'production') {
  globalForQueue.teamQueue = teamQueue;
}
```

- [ ] **Step 2: Создать `apps/bot/src/services/team-worker.ts`**:

```typescript
import { Worker, type Job } from 'bullmq';
import { Redis } from 'ioredis';
import { Bot } from 'grammy';
import { prisma } from '@lamplab/db';
import { logger } from '../logger.js';
import { buildNotifyMessage } from './notify.js';
import { env } from '../env.js';

const DELAY_MS = 50;
const ONBOARDING_DELAY_MS = 30 * 60 * 1000;

export function startTeamWorker(bot: Bot, redisUrl: string) {
  const connection = new Redis(redisUrl, { maxRetriesPerRequest: null, enableReadyCheck: false });

  const worker = new Worker<{ type: string; teamId: number }>(
    'teams',
    async (job: Job<{ type: string; teamId: number }>) => {
      if (job.data.type === 'notify') {
        await handleNotify(bot, job.data.teamId);
      } else if (job.data.type === 'onboarding') {
        await handleOnboarding(bot, job.data.teamId);
      }
    },
    { connection },
  );

  worker.on('failed', (job, err) => {
    logger.error({ jobId: job?.id, err }, 'team job failed');
  });

  logger.info('team worker started');
  return worker;
}

async function handleNotify(bot: Bot, teamId: number) {
  const team = await prisma.team.findUnique({
    where: { id: teamId },
    include: { members: { include: { user: true } } },
  });
  if (!team) return;

  const msg = buildNotifyMessage(
    team,
    env.AI_PROXY_URL,
    env.VPS_HOST,
    'https://lamp-labs2026.github.io/camp',
  );

  for (const member of team.members) {
    try {
      await bot.api.sendMessage(member.user.id.toString(), msg, {
        parse_mode: 'HTML',
        link_preview_options: { is_disabled: true },
      });
      await new Promise((r) => setTimeout(r, DELAY_MS));
    } catch (err) {
      logger.warn({ err, userId: member.user.id.toString() }, 'notify send failed');
    }
  }

  await prisma.team.update({ where: { id: teamId }, data: { notifiedAt: new Date() } });
  logger.info({ teamId }, 'team notified');

  // Запланировать онбординг-проверку через 30 минут
  // Создаём отдельный Queue instance внутри worker-процесса (НЕ импортируем из admin)
  const { Queue } = await import('bullmq');
  const selfQueue = new Queue('teams', { connection: new Redis(redisUrl, { maxRetriesPerRequest: null, enableReadyCheck: false }) });
  await selfQueue.add('onboarding', { type: 'onboarding', teamId }, { delay: 30 * 60 * 1000 });
  await selfQueue.close();
  logger.info({ teamId }, 'onboarding check scheduled for 30min later');
}

async function handleOnboarding(bot: Bot, teamId: number) {
  const team = await prisma.team.findUnique({
    where: { id: teamId },
    include: { members: { include: { user: true } } },
  });
  if (!team) return;

  const checkMsg =
    'Привет! Проверь, всё ли готово:\n\n' +
    '1️⃣ Принял приглашение в GitHub?\n' +
    '2️⃣ Подключился к VPS по SSH?\n' +
    '3️⃣ Открыл Knowledge Base?\n\n' +
    'Ответь кнопками:';

  for (const member of team.members) {
    try {
      await bot.api.sendMessage(member.user.id.toString(), checkMsg, {
        reply_markup: {
          inline_keyboard: [
            [
              { text: '✅ Всё готово', callback_data: `onboard:ok:${member.id}` },
              { text: '❓ Нужна помощь', callback_data: `onboard:help:${member.id}` },
            ],
          ],
        },
      });
      await new Promise((r) => setTimeout(r, DELAY_MS));
    } catch (err) {
      logger.warn({ err }, 'onboarding check send failed');
    }
  }
}
```

- [ ] **Step 3: Подключить worker в `apps/bot/src/index.ts`** — добавить import и вызов в `main()`:

```typescript
import { startTeamWorker } from './services/team-worker.js';

// В функции main(), после startBroadcastWorker:
try {
  startTeamWorker(bot as unknown as Bot, env.REDIS_URL);
} catch (err) {
  logger.error({ err }, 'team worker start failed');
}
```

- [ ] **Step 4: Добавить обработчик onboarding callbacks** в `index.ts`, в секцию `callback_query:data`:

```typescript
if (data.startsWith('onboard:')) {
  const [, action, appIdStr] = data.split(':');
  const appId = Number(appIdStr);
  if (action === 'ok') {
    await prisma.application.update({
      where: { id: appId },
      data: { onboardingGithub: true, onboardingVps: true, onboardingKb: true },
    });
    await ctx.answerCallbackQuery({ text: '🎉 Отлично!' });
    await ctx.editMessageText('✅ Всё настроено. Удачи на практике!');
  } else {
    await ctx.answerCallbackQuery({ text: 'Напиши в поддержку — поможем!' });
    await ctx.editMessageText('Напиши /chat — соединим с ментором.');
  }
  return;
}
```

- [ ] **Step 5: Commit**

```bash
git add apps/bot/src/services/team-worker.ts apps/bot/src/index.ts apps/admin/src/lib/queue.ts
git commit -m "feat(bot): add team-worker for notify and onboarding jobs"
```

---

## Task 6: Bot /status command

**Files:**
- Create: `apps/bot/src/handlers/status.ts`
- Modify: `apps/bot/src/index.ts`

- [ ] **Step 1: Создать `apps/bot/src/handlers/status.ts`**:

```typescript
import type { Context } from 'grammy';
import { prisma } from '@lamplab/db';
import { env } from '../env.js';

const SKILL_LABELS = {
  BEGINNER: '🌱 Начинающий',
  MID: '⚡ Средний',
  STRONG: '🔥 Сильный',
};

export async function sendStatus(ctx: Context) {
  const userId = ctx.from?.id;
  if (!userId) return;

  const app = await prisma.application.findUnique({
    where: { userId: BigInt(userId) },
    include: { team: true, direction: true },
  });

  if (!app) {
    await ctx.reply('Вы ещё не зарегистрированы. Напишите /register.');
    return;
  }

  if (!app.team) {
    await ctx.reply(
      `👤 <b>${app.fullName}</b> (${SKILL_LABELS[app.skillLevel]})\n` +
      `📋 Направление: ${app.direction.title}\n\n` +
      `⏳ Команда ещё не назначена. Скоро придёт уведомление!`,
      { parse_mode: 'HTML' },
    );
    return;
  }

  const lines = [
    `👤 <b>${app.fullName}</b> (${SKILL_LABELS[app.skillLevel]})`,
    `👥 Команда: <b>${app.team.name}</b>`,
  ];

  if (app.team.githubRepo) {
    lines.push(`📁 Репо: github.com/${app.team.githubRepo}`);
  }
  if (app.team.accessToken && env.AI_PROXY_URL) {
    lines.push(`🤖 AI Key: <code>${app.team.accessToken}</code>`);
    lines.push(`   Endpoint: <code>${env.AI_PROXY_URL}</code>`);
  }
  if (app.team.vpsUser && env.VPS_HOST) {
    lines.push(`🖥 VPS: <code>ssh ${app.team.vpsUser}@${env.VPS_HOST}</code>`);
  }
  lines.push(`📚 KB: https://lamp-labs2026.github.io/camp`);

  await ctx.reply(lines.join('\n'), {
    parse_mode: 'HTML',
    link_preview_options: { is_disabled: true },
  });
}
```

- [ ] **Step 2: Зарегистрировать в `apps/bot/src/index.ts`**:

```typescript
import { sendStatus } from './handlers/status.js';

// В секции команд:
bot.command('status', (ctx) => sendStatus(ctx));
```

- [ ] **Step 3: Commit**

```bash
git add apps/bot/src/handlers/status.ts apps/bot/src/index.ts
git commit -m "feat(bot): add /status command"
```

---

## Task 7: Bot /quota command

**Files:**
- Create: `apps/bot/src/handlers/quota.ts`
- Modify: `apps/bot/src/index.ts`

CLIProxyAPI отдаёт usage через management API. Если endpoint недоступен — показываем fallback.

- [ ] **Step 1: Создать `apps/bot/src/handlers/quota.ts`**:

```typescript
import type { Context } from 'grammy';
import { prisma } from '@lamplab/db';
import { env } from '../env.js';
import { logger } from '../logger.js';

const TEAM_LIMIT = 500_000;

async function fetchUsage(teamToken: string): Promise<number | null> {
  if (!env.AI_PROXY_URL || !env.AI_PROXY_MGMT_SECRET) return null;
  try {
    const baseUrl = env.AI_PROXY_URL.replace('/v1', '');
    const res = await fetch(`${baseUrl}/management/usage`, {
      headers: {
        Authorization: `Bearer ${env.AI_PROXY_MGMT_SECRET}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ token: teamToken }),
      method: 'POST',
      signal: AbortSignal.timeout(5000),
    });
    if (!res.ok) return null;
    const data = await res.json() as { tokens_used?: number };
    return data.tokens_used ?? null;
  } catch (err) {
    logger.warn({ err }, 'quota fetch failed');
    return null;
  }
}

export async function sendQuota(ctx: Context) {
  const userId = ctx.from?.id;
  if (!userId) return;

  const app = await prisma.application.findUnique({
    where: { userId: BigInt(userId) },
    include: { team: true },
  });

  if (!app?.team) {
    await ctx.reply('Команда ещё не назначена.');
    return;
  }

  if (!app.team.accessToken) {
    await ctx.reply('AI-токен команды ещё не выдан.');
    return;
  }

  const used = await fetchUsage(app.team.accessToken);
  if (used === null) {
    await ctx.reply(`🤖 Команда: <b>${app.team.name}</b>\nДанные по квоте временно недоступны.`, { parse_mode: 'HTML' });
    return;
  }

  const pct = Math.round((used / TEAM_LIMIT) * 100);
  const bar = '█'.repeat(Math.floor(pct / 10)) + '░'.repeat(10 - Math.floor(pct / 10));

  await ctx.reply(
    `🤖 <b>AI квота — ${app.team.name}</b>\n\n` +
    `[${bar}] ${pct}%\n` +
    `Использовано: ${used.toLocaleString()} / ${TEAM_LIMIT.toLocaleString()} токенов\n` +
    `Осталось: ~${(TEAM_LIMIT - used).toLocaleString()} токенов`,
    { parse_mode: 'HTML' },
  );
}
```

- [ ] **Step 2: Зарегистрировать команду в `index.ts`**:

```typescript
import { sendQuota } from './handlers/quota.js';
bot.command('quota', (ctx) => sendQuota(ctx));
```

- [ ] **Step 3: Commit**

```bash
git add apps/bot/src/handlers/quota.ts apps/bot/src/index.ts
git commit -m "feat(bot): add /quota command with CLIProxyAPI usage"
```

---

## Task 8: Admin Teams page

**Files:**
- Create: `apps/admin/src/app/(app)/teams/page.tsx`
- Create: `apps/admin/src/app/(app)/teams/actions.ts`
- Create: `apps/admin/src/app/(app)/teams/[id]/page.tsx`
- Modify: `apps/admin/src/components/sidebar.tsx`

Страница Teams — список команд с кнопками создать / назначить членов / разослать.

- [ ] **Step 1: Создать `apps/admin/src/app/(app)/teams/actions.ts`**:

```typescript
'use server';
import { prisma } from '@lamplab/db';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { teamQueue } from '@/lib/queue';

export async function saveTeam(formData: FormData) {
  const id = Number(formData.get('id') ?? 0);
  const name = String(formData.get('name') ?? '').trim();
  const projectSlug = String(formData.get('projectSlug') ?? '').trim() || null;
  const accessToken = String(formData.get('accessToken') ?? '').trim() || null;
  const githubRepo = String(formData.get('githubRepo') ?? '').trim() || null;
  const vpsUser = String(formData.get('vpsUser') ?? '').trim() || null;
  const vpsPassword = String(formData.get('vpsPassword') ?? '').trim() || null;

  if (!name) throw new Error('Название команды обязательно');

  if (id) {
    await prisma.team.update({ where: { id }, data: { name, projectSlug, accessToken, githubRepo, vpsUser, vpsPassword } });
  } else {
    await prisma.team.create({ data: { name, projectSlug, accessToken, githubRepo, vpsUser, vpsPassword } });
  }

  revalidatePath('/teams');
  redirect('/teams');
}

export async function assignMember(formData: FormData) {
  const teamId = Number(formData.get('teamId'));
  const applicationId = Number(formData.get('applicationId'));
  if (!teamId || !applicationId) return;
  await prisma.application.update({ where: { id: applicationId }, data: { teamId } });
  revalidatePath('/teams');
}

export async function removeMember(formData: FormData) {
  const applicationId = Number(formData.get('applicationId'));
  if (!applicationId) return;
  await prisma.application.update({ where: { id: applicationId }, data: { teamId: null } });
  revalidatePath('/teams');
}

export async function notifyTeam(formData: FormData) {
  const teamId = Number(formData.get('teamId'));
  const force = formData.get('force') === 'true';
  if (!teamId) return;

  const team = await prisma.team.findUnique({ where: { id: teamId } });
  if (!team) return;
  if (team.notifiedAt && !force) {
    throw new Error(`Уже разослано ${team.notifiedAt.toLocaleString()}. Передайте force=true для повторной рассылки.`);
  }

  await teamQueue.add('notify', { type: 'notify', teamId });
  revalidatePath('/teams');
}

export async function suggestTeams(formData: FormData) {
  // Получаем все нераспределённые заявки
  const unassigned = await prisma.application.findMany({
    where: { teamId: null },
    include: { direction: true },
    orderBy: { skillLevel: 'asc' },
  });

  const payload = unassigned.map((a) => ({
    id: a.id,
    name: a.fullName,
    skill: a.skillLevel,
    direction: a.direction.slug,
  }));

  const aiBaseUrl = process.env.AI_PROXY_URL ?? '';
  const aiKey = process.env.AI_PROXY_MGMT_SECRET ?? '';

  if (!aiBaseUrl || !aiKey) {
    throw new Error('AI_PROXY_URL или AI_PROXY_MGMT_SECRET не настроены');
  }

  const prompt = `You are a team formation assistant. Given these ${payload.length} students, create balanced teams of 4-5 people each. Each team should ideally have: 1 STRONG, 1-2 MID, 1-2 BEGINNER. Try to mix directions. Return ONLY valid JSON array: [{"teamName": "Team Alpha", "members": [<applicationId>, ...]}, ...]. Students: ${JSON.stringify(payload)}`;

  const res = await fetch(`${aiBaseUrl}/chat/completions`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${aiKey}` },
    body: JSON.stringify({
      model: 'deepseek-chat',
      messages: [{ role: 'user', content: prompt }],
      response_format: { type: 'json_object' },
    }),
  });

  if (!res.ok) throw new Error('AI request failed');
  const data = await res.json() as any;
  const content = data.choices?.[0]?.message?.content ?? '[]';

  // Вернуть JSON — клиент распарсит и отобразит
  return content;
}
```

- [ ] **Step 2: Создать `apps/admin/src/app/(app)/teams/page.tsx`**:

```typescript
import { prisma } from '@lamplab/db';
import { Badge, Button, EmptyState, Table, Td, Th, Card } from '@/components/ui';
import Link from 'next/link';
import { saveTeam, notifyTeam } from './actions';
import { Users } from 'lucide-react';

export const dynamic = 'force-dynamic';

const SKILL_BADGE: Record<string, string> = {
  BEGINNER: '🌱 Нач',
  MID: '⚡ Ср',
  STRONG: '🔥 Сил',
};

export default async function TeamsPage() {
  const [teams, unassigned] = await Promise.all([
    prisma.team.findMany({
      include: { members: { include: { direction: true } } },
      orderBy: { createdAt: 'asc' },
    }),
    prisma.application.findMany({
      where: { teamId: null },
      include: { direction: true },
      orderBy: { createdAt: 'asc' },
    }),
  ]);

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <h1 className="text-2xl font-semibold">Команды</h1>
        <Link href="/teams/new">
          <Button size="sm">+ Создать команду</Button>
        </Link>
      </div>

      {/* Нераспределённые заявки */}
      {unassigned.length > 0 && (
        <Card>
          <div className="mb-3 flex items-center gap-2 text-sm font-medium text-zinc-300">
            <Users className="h-4 w-4" />
            Нераспределённые ({unassigned.length})
          </div>
          <div className="flex flex-wrap gap-2">
            {unassigned.map((a) => (
              <span key={a.id} className="rounded border border-border px-2 py-1 text-xs text-zinc-300">
                {SKILL_BADGE[a.skillLevel]} {a.fullName} · {a.direction.title}
              </span>
            ))}
          </div>
        </Card>
      )}

      {/* Список команд */}
      {teams.length === 0 ? (
        <EmptyState title="Команд пока нет" description="Создайте первую команду." />
      ) : (
        <div className="space-y-3">
          {teams.map((team) => (
            <Card key={team.id}>
              <div className="flex items-start justify-between">
                <div>
                  <div className="font-medium">{team.name}</div>
                  {team.projectSlug && <div className="text-xs text-zinc-400">{team.projectSlug}</div>}
                  <div className="mt-2 flex flex-wrap gap-1">
                    {team.members.map((m) => (
                      <Badge key={m.id}>{SKILL_BADGE[m.skillLevel]} {m.fullName}</Badge>
                    ))}
                  </div>
                </div>
                <div className="flex gap-2">
                  <Link href={`/teams/${team.id}`}>
                    <Button size="sm" variant="ghost">Редактировать</Button>
                  </Link>
                  <form action={notifyTeam}>
                    <input type="hidden" name="teamId" value={team.id} />
                    <Button
                      type="submit"
                      size="sm"
                      variant={team.notifiedAt ? 'secondary' : 'primary'}
                      disabled={false}
                    >
                      {team.notifiedAt ? `✅ Разослано` : '📨 Разослать доступы'}
                    </Button>
                  </form>
                </div>
              </div>
            </Card>
          ))}
        </div>
      )}
    </div>
  );
}
```

- [ ] **Step 3: Создать `apps/admin/src/app/(app)/teams/[id]/page.tsx`** — страница редактирования команды с формой и таблицей членов (использует saveTeam, assignMember, removeMember из actions):

```typescript
import { prisma } from '@lamplab/db';
import { Badge, Button, Card, Input, Table, Td, Th } from '@/components/ui';
import { saveTeam, assignMember, removeMember } from '../actions';
import { notFound } from 'next/navigation';

export const dynamic = 'force-dynamic';

const PROJECT_SLUGS = ['01-ai-assistant', '02-mini-dashboard', '03-automation-bot', '04-dev-tool'];
const SKILL_BADGE: Record<string, string> = { BEGINNER: '🌱', MID: '⚡', STRONG: '🔥' };

export default async function TeamDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const isNew = id === 'new';

  const [team, unassigned] = await Promise.all([
    isNew ? null : prisma.team.findUnique({
      where: { id: Number(id) },
      include: { members: { include: { direction: true, user: true } } },
    }),
    prisma.application.findMany({
      where: { teamId: null },
      include: { direction: true },
      orderBy: { fullName: 'asc' },
    }),
  ]);

  if (!isNew && !team) notFound();

  return (
    <div className="space-y-6 max-w-2xl">
      <h1 className="text-2xl font-semibold">{isNew ? 'Новая команда' : team!.name}</h1>

      {/* Форма редактирования */}
      <Card>
        <form action={saveTeam} className="space-y-3">
          {team && <input type="hidden" name="id" value={team.id} />}
          <div><label className="text-xs text-zinc-400">Название</label><Input name="name" defaultValue={team?.name ?? ''} required /></div>
          <div>
            <label className="text-xs text-zinc-400">Проект</label>
            <select name="projectSlug" defaultValue={team?.projectSlug ?? ''} className="h-9 w-full rounded-md border border-border bg-bg px-3 text-sm mt-1">
              <option value="">— не выбран —</option>
              {PROJECT_SLUGS.map(s => <option key={s} value={s}>{s}</option>)}
            </select>
          </div>
          <div><label className="text-xs text-zinc-400">AI Access Token</label><Input name="accessToken" defaultValue={team?.accessToken ?? ''} /></div>
          <div><label className="text-xs text-zinc-400">GitHub Repo (org/repo)</label><Input name="githubRepo" defaultValue={team?.githubRepo ?? ''} /></div>
          <div><label className="text-xs text-zinc-400">VPS User</label><Input name="vpsUser" defaultValue={team?.vpsUser ?? ''} /></div>
          <div><label className="text-xs text-zinc-400">VPS Password</label><Input name="vpsPassword" defaultValue={team?.vpsPassword ?? ''} type="password" /></div>
          <Button type="submit">Сохранить</Button>
        </form>
      </Card>

      {/* Члены команды */}
      {team && (
        <Card>
          <div className="font-medium mb-3">Члены команды ({team.members.length})</div>
          {team.members.length > 0 && (
            <Table>
              <thead><tr><Th>ФИО</Th><Th>Уровень</Th><Th>GitHub</Th><Th>Онбординг</Th><Th></Th></tr></thead>
              <tbody>
                {team.members.map(m => (
                  <tr key={m.id}>
                    <Td>{m.fullName}</Td>
                    <Td><Badge>{SKILL_BADGE[m.skillLevel]} {m.skillLevel}</Badge></Td>
                    <Td className="text-zinc-400">{m.githubUsername ?? '—'}</Td>
                    <Td className="text-xs">
                      {m.onboardingGithub ? '✅' : '⬜'} GH &nbsp;
                      {m.onboardingVps ? '✅' : '⬜'} VPS &nbsp;
                      {m.onboardingKb ? '✅' : '⬜'} KB
                    </Td>
                    <Td>
                      <form action={removeMember}>
                        <input type="hidden" name="applicationId" value={m.id} />
                        <Button size="sm" variant="ghost" type="submit">Убрать</Button>
                      </form>
                    </Td>
                  </tr>
                ))}
              </tbody>
            </Table>
          )}

          {/* Добавить участника */}
          {unassigned.length > 0 && (
            <form action={assignMember} className="mt-3 flex gap-2">
              <input type="hidden" name="teamId" value={team.id} />
              <select name="applicationId" className="h-9 flex-1 rounded-md border border-border bg-bg px-3 text-sm">
                {unassigned.map(a => (
                  <option key={a.id} value={a.id}>{SKILL_BADGE[a.skillLevel]} {a.fullName} · {a.direction.title}</option>
                ))}
              </select>
              <Button type="submit" size="sm">Добавить</Button>
            </form>
          )}
        </Card>
      )}
    </div>
  );
}
```

- [ ] **Step 4: Добавить Teams в сайдбар** — в `apps/admin/src/components/sidebar.tsx` добавить в массив `items` после `applications`:

```typescript
import { Users2 } from 'lucide-react'; // добавить в импорт

// В items:
{ href: '/teams', label: 'Команды', Icon: Users2 },
```

- [ ] **Step 5: Запустить dev-сервер, проверить вручную**

```bash
pnpm dev
```

Открыть `http://localhost:3000/teams`. Убедиться: страница загружается, сайдбар показывает "Команды", форма создания работает.

- [ ] **Step 6: Commit**

```bash
git add apps/admin/src/app/\(app\)/teams/ apps/admin/src/components/sidebar.tsx
git commit -m "feat(admin): add Teams page with member assignment and notify"
```

---

## Task 9: Финальная проверка и typecheck

- [ ] **Step 1: TypeScript проверка**

```bash
pnpm typecheck
```

Ожидаем: 0 errors. Если есть — исправить.

- [ ] **Step 2: Запустить все тесты**

```bash
cd apps/bot && pnpm test
```

Ожидаем: 6 passed.

- [ ] **Step 3: End-to-end проверка вручную**
  1. Зарегистрироваться в боте через `/register` — заполнить все поля включая GitHub и уровень
  2. В Prisma Studio проверить запись с `githubUsername` и `skillLevel`
  3. В админке создать команду, назначить участника
  4. Нажать "Разослать доступы" — в боте получить сообщение
  5. Написать `/status` — получить карточку команды
  6. Написать `/quota` — получить информацию о квоте

- [ ] **Step 4: Final commit**

```bash
git add -A
git commit -m "chore: final typecheck and integration verification"
```
