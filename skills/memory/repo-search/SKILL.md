---
name: repo-search
description: Use when the task requires repo-wide semantic code retrieval, implementation lookup, test discovery, API/repository/projection/consumer navigation, or broad codebase exploration. Triggers include "where is this implemented", "which files should I inspect first", "what tests cover this", "what code is affected", and "find related code".
allowed-tools: contextweaver_codebase-retrieval, Read, Grep, Glob
---

# Repo Search

Use this skill when the task is primarily about finding code, tests, or file ownership in the current repository.

## When to use

Use this skill for questions like:

- Where is this implemented?
- Which files should I inspect first?
- What tests cover this behavior?
- What modules or consumers are affected by this change?
- Find the most relevant code for this task.

## When NOT to use

Do not use this skill for:

- long-term notes or historical decisions
- baselines, workflow docs, or persistent project memory
- session memory, user preferences, or skill retrieval

For those, use OpenViking instead.

## How to use

1. Use `contextweaver_codebase-retrieval` first.
2. Set `repo_path` to the current repository.
3. Write `information_request` as a natural-language developer task.
4. Use `technical_terms` only for known exact symbols, paths, or concepts.
5. Return:
   - the most relevant files/modules
   - why each is relevant
   - the recommended first inspection order

## Output style

Prefer concise, developer-oriented results:

- Primary entrypoints
- Supporting files/tests
- Ownership or likely edit boundaries

## Example

If the user asks:

> Where is replay persistence implemented and what tests cover it?

Use ContextWeaver to retrieve the most relevant repository files, then summarize:

- API entrypoint
- repository/storage implementation
- key tests
- likely adjacent modules
