---
name: stardrifter-orchestration
description: "Use when working with /home/yuanzhi/Develop/tools/stardrifter-orchestration-mvp to inspect or operate the PostgreSQL-backed control plane, explain the repo workflow, check task progress, recover blocked work, or run supervisor/story/worker loops."
---

# Stardrifter Orchestration

适用于 `~/Develop/tools/stardrifter-orchestration-mvp` 的编排控制面工作流。

目标：

- 快速解释仓库的真实执行链路
- 直接连接 PostgreSQL 控制面检查任务、Story、作业、阻塞
- 运行或排查 `worker` / `story` / `supervisor` / UI
- 恢复可重试的阻塞任务，并给出当前推进状态

## 何时使用

- 用户要求“检查编排器任务进度/阻塞/执行状态”
- 用户要求“解释 stardrifter-orchestration-mvp 的工作流程”
- 用户要求“从 PostgreSQL / Docker 里查控制面状态”
- 用户要求“启动、恢复、重试 supervisor / story runner / worker”

## 项目入口

- 仓库：`/home/yuanzhi/Develop/tools/stardrifter-orchestration-mvp`
- 运行项目目录：通常是 `/home/yuanzhi/Develop/playground/stardrifter`
- PostgreSQL 容器：`stardrifter-orchestration-postgres`
- 默认数据库：
  - DSN: `postgresql://stardrifter:stardrifter@localhost:5432/stardrifter_orchestration`
  - DB: `stardrifter_orchestration`
  - User: `stardrifter`
  - Password: `stardrifter`

## 真实工作流

按当前代码，主链路是：

1. GitHub Issue 导入 staging
2. projection/governance 同步到 `work_item`、`work_dependency`、`program_epic`、`program_story`
3. `supervisor_cli` 轮询数据库，启动 `story_runner_cli`
4. `story_runner_cli` drain 某个 Story 下的任务
5. `worker` claim `work_item` 并执行 verifier / executor
6. 执行结果写回 `execution_run`、`verification_evidence`、`work_item`

常用命令：

```bash
export STARDRIFTER_ORCHESTRATION_DSN='postgresql://stardrifter:stardrifter@localhost:5432/stardrifter_orchestration'

python3 -m stardrifter_orchestration_mvp.supervisor_cli \
  --dsn "$STARDRIFTER_ORCHESTRATION_DSN" \
  --repo codefromkarl/stardrifter \
  --project-dir /home/yuanzhi/Develop/playground/stardrifter \
  --log-dir /home/yuanzhi/Develop/tools/stardrifter-orchestration-mvp/.run-logs/supervisor-live

python3 -m stardrifter_orchestration_mvp.story_runner_cli \
  --story-issue-number 24 \
  --worker-name story-runner \
  --workdir /home/yuanzhi/Develop/playground/stardrifter

python3 -m stardrifter_orchestration_mvp.cli \
  --worker-name local-worker \
  --workdir /home/yuanzhi/Develop/playground/stardrifter
```

## 当前执行器事实

- 当前默认 Story 执行命令是 `python3 -m stardrifter_orchestration_mvp.codex_task_executor`
- 默认 codex 模型是 `gpt-5.4-mini`，可用 `STARDRIFTER_CODEX_MODEL` 覆盖
- Story executor 已切到 codex；Story/Epic decomposition 仍默认走 opencode 路径

## 数据库检查顺序

优先查这些表：

- `work_item`：任务状态、阻塞原因、decision_required
- `work_dependency`：依赖链
- `execution_job`：story_worker / decomposition 的进程级作业
- `execution_run`：单个任务执行结果
- `program_story` / `program_epic`：治理层状态

常用 SQL：

```sql
SELECT status::text, COUNT(*)
FROM work_item
WHERE repo='codefromkarl/stardrifter'
GROUP BY status
ORDER BY status;

SELECT id, source_issue_number, canonical_story_issue_number, title, status::text, blocked_reason, decision_required, updated_at
FROM work_item
WHERE repo='codefromkarl/stardrifter' AND status='blocked'
ORDER BY updated_at DESC;

SELECT id, job_kind, status, story_issue_number, work_id, worker_name, pid, started_at, finished_at, exit_code
FROM execution_job
WHERE repo='codefromkarl/stardrifter'
ORDER BY id DESC
LIMIT 20;

SELECT id, work_id, worker_name, status::text, exit_code, started_at, finished_at, summary
FROM execution_run
WHERE work_id = 'issue-123'
ORDER BY id DESC
LIMIT 10;
```

## 阻塞处理

优先区分：

- 可自动恢复：
  - `path-conflict:*`
  - `wave-not-allowed:*`
  - 明确的 retryable executor failure
- 需要人工判断：
  - `already_satisfied_without_commit_evidence`
  - `git_commit_failed`
  - schema 缺失 / 配置缺失 / 模型不存在

恢复任务时，优先走控制面动作，不要直接手改库状态：

- 使用 `console_actions.run_task_retry_action(...)`
- 或调用 `/api/repos/{repo}/tasks/{work_id}/retry`

## 检查“是否持续推进”

不要只看 `running` 进程。必须同时检查：

1. `work_item` 中 `done` 是否增长
2. `execution_job` 是否反复 failed / restart loop
3. `execution_run` 的最新失败摘要是否重复
4. `blocked` 数量是否上升

如果 `running` 还在，但 `done` 不增长且同一 Story 反复失败，应判定为“没有持续推进”。
