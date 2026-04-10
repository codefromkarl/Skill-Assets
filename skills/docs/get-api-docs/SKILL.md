---
name: get-api-docs
description: >
  Use this skill when you need documentation for a third-party library, SDK, or API
  before writing code that uses it — for example, "use the OpenAI API", "call the
  Stripe API", "use the Anthropic SDK", "query Pinecone", or any time the user asks
  you to write code against an external service and you need current API reference.
  Fetch the docs with chub before answering, rather than relying on training knowledge.
---

# Get API Docs via chub

When you need documentation for a library or API, fetch it with the `chub` CLI
rather than guessing from training data. This gives you the current, correct API.

## Token Safety Rules

**Context Hub 文档会直接进入 Agent context window，必须控制注入量：**

- 90% 的文档在 5-20KB（1k-5k tokens），安全范围
- 少数文档 > 50KB（>12k tokens），必须使用文件模式
- 每次 `chub get` 还会追加 annotation + feedback 提示（~400 tokens）

**获取策略：始终用 `-o` 写文件，用 Read 工具按需读取**

```bash
# ✅ 推荐：写入文件，按需分段读取（token 可控）
chub get <id> --lang py -o .context/<id>.md

# ❌ 避免：直接 stdout（全文注入 context，token 不可控）
chub get <id> --lang py
```

## Step 1 — Find the right doc ID

```bash
chub search "<library name>" --json
```

Pick the best-matching `id` from the results (e.g. `openai/chat`, `anthropic/sdk`,
`stripe/api`). If nothing matches, try a broader term.

**验证相关性**：检查 search 返回的 `description` 字段，确认是你要的文档再进入 Step 2。
不要仅凭 ID 猜测就 fetch。

## Step 2 — Fetch docs to file

```bash
# 创建 .context 目录（如不存在）
mkdir -p .context

# 写入文件，避免 stdout 注入
chub get <id> --lang py -o .context/<id>.md
```

Omit `--lang` if the doc has only one language variant — it will be auto-selected.

## Step 3 — Read docs on demand

```bash
# 先看文件大小
wc -c .context/<id>.md

# < 10KB：一次读完
# Read tool: .context/<id>.md

# > 10KB：分段读取，优先看关键部分
# Read tool: .context/<id>.md (offset=1, limit=100)
```

Read the fetched content and use it to write accurate code or answer the question.
Do not rely on memorized API shapes — use what the docs say.

## Step 4 — Annotate what you learned (MANDATORY)

**After completing any task that used `chub get` docs, you MUST annotate.**

Review what you learned during the task. If you discovered anything not obvious from the doc,
run annotate immediately — do not skip this step:

```bash
chub annotate <id> "Webhook verification requires raw body — do not parse before verifying"
```

What to annotate:
- Environment-specific gotchas (e.g., "requires raw body for webhook verification")
- Version-specific notes (e.g., "v3 API requires different auth header format")
- Project-specific context (e.g., "we use the batch endpoint, not individual calls")
- Error resolutions (e.g., "rate limit errors need exponential backoff with jitter")

If the doc was perfectly accurate and nothing unexpected happened, you may skip annotation.
But when in doubt, annotate — it costs nothing and helps future sessions.

Annotations are local, persist across sessions, and appear automatically on future
`chub get` calls. Keep notes concise and actionable. Don't repeat what's already in
the doc.

## Step 5 — Give feedback

Always rate the doc after using it. This helps authors fix outdated or incorrect
docs and prioritize improvements. Include a label and a brief comment explaining
what was good or what needs fixing — specific feedback is the most valuable.

```bash
chub feedback <id> up --label accurate "Clear examples, models are current"
chub feedback <id> down --label outdated "Lists gpt-4o as latest but gpt-5.4 is out"
```

Available labels: `outdated`, `inaccurate`, `incomplete`, `wrong-examples`,
`wrong-version`, `poorly-structured`, `accurate`, `well-structured`, `helpful`,
`good-examples`.

If you notice the doc has wrong model names, deprecated APIs, missing features,
or incorrect code patterns, always leave a downvote with details so it can be fixed.

## Quick reference

| Goal | Command |
|------|---------|
| Find a doc | `chub search "stripe" --json` |
| Verify ID | Check `description` field from search result |
| Fetch to file | `chub get stripe/api --lang py -o .context/stripe.md` |
| Fetch multiple | `chub get openai/chat stripe/api -o .context/` |
| Save a note | `chub annotate stripe/api "needs raw body"` |
| List notes | `chub annotate --list` |
| Rate a doc | `chub feedback stripe/api up` |

## Notes

- IDs are `<author>/<name>` — confirm the ID from search before fetching
- If multiple languages exist and you don't pass `--lang`, chub will tell you which are available
- Use `--file references/xxx.md` for specific reference files, `--full` for everything
- Always prefer `-o .context/` over direct stdout to control token usage
