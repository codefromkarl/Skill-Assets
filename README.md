# Skills 资产仓库

这是一个面向个人工作流的第一方 skill 仓库，用来统一管理你在 `~/.claude` 与 `~/.codex` 中长期维护、可复用、可迁移的 skills 资产。

它的目标不是“把本机所有技能都收进来”，而是把真正值得版本化的技能沉淀成一个可维护的知识库：

- 仓库内按类别分层组织，便于规划、查找和扩展。
- 部署时自动扁平化，兼容 `~/.claude/skills` 与 `~/.codex/skills` 的现有加载方式。
- 同步时优先复用已有分类；新发现但未归类的 skill 会进入 `skills/inbox/` 等待人工整理。

## 分析范围

本次规划覆盖以下第一方来源：

- `~/.claude/skills`
- `~/.claude/commands`
- `~/.codex/skills`

本仓库默认不直接纳入以下内容：

- `plugins/cache`
- `plugins/marketplaces`
- `.system`
- 其他插件或平台自带的 vendor / cache skills

原因很直接：这些目录通常是第三方分发、系统内置或缓存副本，不适合被你的私有 skill 仓库二次 vendoring。

## 盘点结论

当前纳入管理的第一方 skills 一共 42 个，分成 8 个类型：

| 类型 | 数量 | 说明 |
| --- | ---: | --- |
| `browser` | 3 | 浏览器自动化、会话复用、浏览器运行时能力 |
| `desktop` | 2 | 桌面控制与远程终端操作 |
| `frontend` | 3 | 前端调试、信息架构、UI/UX 设计 |
| `workflow` | 8 | 开发流程、重构、计划执行、验证闭环 |
| `memory` | 6 | 项目记忆、检索、迁移上下文 |
| `docs` | 2 | README / API 文档获取与编写 |
| `orchestration` | 2 | 长任务编排与控制面操作 |
| `search-visibility` | 16 | GEO / SEO / 可见性分析与交付 |

来源分布：

- 18 个为 `Claude + Codex` 共享 skills
- 22 个仅存在于 `Claude` 顶层 skills
- 2 个仅存在于 `Codex` 顶层 skills

## 目录规划

仓库内采用“分类存储、部署扁平化”的结构：

```text
skills/
  browser/
  desktop/
  docs/
  frontend/
  memory/
  orchestration/
  search-visibility/
  workflow/
  inbox/
```

每个具体 skill 的标准路径为：

```text
skills/<category>/<skill-name>/
```

例如：

```text
skills/browser/agent-browser/
skills/frontend/frontend-debugging/
skills/search-visibility/geo-report/
skills/workflow/systematic-debugging/
```

这样做有三个直接收益：

1. 仓库内部更适合长期演进，能够按能力域管理，而不是按字母堆平。
2. README、索引、同步脚本都能围绕“分类”工作，减少失控增长。
3. 部署脚本仍然把目录扁平同步到 `~/.claude/skills` 与 `~/.codex/skills`，不影响现有使用习惯。

## 分类说明

### 1. `browser`

这类 skill 负责“进入网页环境并完成操作”，是网页抓取、页面交互、登录态复用和浏览器驱动的基础层。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `agent-browser` | 通用浏览器自动化入口，负责打开页面、抓取 DOM、点击、填写、截图与页面测试。 | Claude + Codex |
| `live-browser-attach` | 复用已经登录的本地 Chrome / Chromium / Brave 会话，避免重复登录。 | Claude + Codex |
| `lightpanda` | 轻量级浏览器/抓取运行时能力，适合补充浏览器驱动类任务。 | Claude |

### 2. `desktop`

这类 skill 处理浏览器以外的系统交互能力，一个偏本机 GUI，一个偏远程终端。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `desktop-control-linux-x11` | 在 Linux/X11 环境下执行鼠标键盘控制、截图反馈与 GUI 故障排查。 | Claude + Codex |
| `remote-ssh-control` | 用 SSH 批量远程执行命令、跳板机多跳与日志采集。 | Claude + Codex |

### 3. `frontend`

这类 skill 面向前端体验本身，分别解决“坏了”“不合理”“要更好看”三类问题。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `frontend-debugging` | 系统化定位 CSS、布局、交互失效与浏览器表现异常，并要求验证闭环。 | Claude + Codex |
| `frontend-logic-design` | 审查信息架构、交互一致性、导航层级、容器选型是否合理。 | Claude + Codex |
| `ui-ux-pro-max` | 提供更偏设计与实现联动的 UI/UX 方案库，覆盖风格、版式、动效与组件层。 | Claude + Codex |

### 4. `workflow`

这类 skill 是开发主流程的骨架，适合做默认工程方法的标准化。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `command-guide` | Claude Code Workflow 命令索引与导航中心，帮助快速找到命令、工作流与 agent 入口。 | Claude + Codex |
| `executing-plans` | 用于执行已经写好的实现计划，把计划拆成实际落地步骤。 | Claude + Codex |
| `finishing-a-development-branch` | 在开发完成后，指导如何收尾、合并、发 PR 或清理分支。 | Claude + Codex |
| `subagent-driven-development` | 用于把独立子任务分配给多个 agent 并并行推进。 | Claude + Codex |
| `systematic-debugging` | 在修 bug 前先走系统化诊断流程，避免拍脑袋修复。 | Claude + Codex |
| `test-driven-development` | 在功能开发或 bugfix 开始前建立 TDD 约束。 | Claude + Codex |
| `verification-before-completion` | 在宣称“修好了”之前强制做验证，避免无证据完成。 | Claude + Codex |
| `code-refactor` | 用于低风险、可验证的重构和技术债治理。 | Codex |

### 5. `memory`

这类 skill 用于构建“先检索、再理解、再沉淀”的项目知识循环。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `project-memory-hub` | 项目记忆主入口，负责分析前读取、分析中校验、开发后回写。 | Claude + Codex |
| `memory-init` | 首次进入项目时初始化项目记忆与模块认知。 | Claude |
| `memory-load` | 在分析前加载既有项目记忆，减少重复探索。 | Claude |
| `memory-save` | 在开发完成后把稳定结论写回记忆系统。 | Claude |
| `migration-context` | 用于旧系统到新系统的迁移映射、保留/重构边界判断。 | Claude |
| `repo-search` | 面向仓库级语义检索、实现定位、影响范围分析。 | Claude |

### 6. `docs`

这类 skill 负责“写对文档”和“先拿到正确文档再写代码”。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `readme-bilingual-author` | 重写或维护 README、README.en.md、README.zh-CN.md，并按仓库首页标准组织内容。 | Claude + Codex |
| `get-api-docs` | 在接第三方 API / SDK 之前，先通过外部文档源获取最新参考，而不是靠记忆猜接口。 | Claude |

### 7. `orchestration`

这类 skill 面向长流程、多任务和控制面，不是普通单文件开发 skill。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `taskplane` | 把复杂工作放到 Taskplane 控制面执行、恢复、验证和重规划。 | Claude + Codex |
| `stardrifter-orchestration` | 面向 `stardrifter-orchestration-mvp` 控制面仓库的专用运维与诊断 skill。 | Codex |

### 8. `search-visibility`

这是当前规模最大的技能簇，职责是网站在搜索引擎、AI 搜索和答案引擎中的可见性分析、优化与交付。

| Skill | 作用 | 来源 |
| --- | --- | --- |
| `geo` | GEO 总入口，覆盖 AI 搜索可见性、引用性、爬虫、llms.txt、schema、报告生成。 | Claude + Codex |
| `geo-audit` | 全站 GEO 审计编排，输出综合评分和行动项。 | Claude |
| `geo-brand-mentions` | 检查品牌在 Reddit、YouTube 等 AI 常用语料平台上的提及与权威度。 | Claude |
| `geo-citability` | 评估页面段落是否容易被 AI 引用，并给出改写建议。 | Claude |
| `geo-compare` | 对比两次 GEO 审计结果，生成月度进展报告。 | Claude |
| `geo-content` | 评估内容质量、E-E-A-T 与 AI 引用适配性。 | Claude |
| `geo-crawlers` | 检查 robots、meta、header 对 AI crawler 的可访问性。 | Claude |
| `geo-llmstxt` | 分析或生成 `llms.txt`。 | Claude |
| `geo-platform-optimizer` | 按 ChatGPT、Perplexity、Google AI Overviews、Gemini 等平台分别给出优化建议。 | Claude |
| `geo-proposal` | 基于审计结果自动生成客户提案。 | Claude |
| `geo-prospect` | 面向 GEO 服务销售漏斗的 prospect 管理。 | Claude |
| `geo-report` | 生成面向客户交付的 GEO 审计报告。 | Claude |
| `geo-report-pdf` | 把审计结果输出成 PDF 版正式报告。 | Claude |
| `geo-schema` | 检测、验证并生成适合 AI 可发现性的 Schema.org 结构化数据。 | Claude |
| `geo-technical` | 做偏技术 SEO / GEO 的底层审计，如 SSR、性能、抓取、索引与安全。 | Claude |
| `seo` | 更传统也更通用的 SEO 总入口，覆盖页面、站点、技术、内容、Schema、GitHub SEO 等。 | Claude |

## 规划建议

如果你要继续把这个仓库长期维护下去，建议坚持下面几条规则：

1. 只把“你自己要维护的第一方 skill”放进仓库，不把插件市场缓存和系统自带技能直接 vendoring 进来。
2. 顶层只保留能力域目录，不再回到 `skills/<skill-name>/` 的扁平堆放。
3. 新 skill 首次同步时先落到 `skills/inbox/`，确认稳定后再移动到正式分类。
4. `search-visibility` 这类技能簇已经形成产品线，后续可以单独拆出一个子仓库或子文档体系。
5. `memory-*`、`workflow-*`、`verification-*` 这组技能已经接近默认工程方法，适合继续标准化成模板组合。

## 使用方式

### 从本机同步到仓库

```bash
./sync-skills.sh
```

行为说明：

- 只扫描顶层的用户自维护 skills / commands。
- 已有分类的 skill 会同步回原分类目录。
- 新 skill 会自动落到 `skills/inbox/`。
- 同步后自动重新生成 `SKILLS_INDEX.md`。

### 从仓库部署到本机

```bash
./deploy-skills.sh
```

行为说明：

- 仓库内使用分类目录。
- 部署时会自动扁平同步到：
  - `~/.claude/skills`
  - `~/.codex/skills`

### 重新生成索引

```bash
python3 generate-index.py
```

## 相关文件

- `README.md`: 仓库定位、分类体系和维护规则
- `SKILLS_INDEX.md`: 自动生成的技能索引
- `sync-skills.sh`: 从本机第一方 skills 同步到仓库
- `deploy-skills.sh`: 从仓库分类目录部署到本机扁平目录
