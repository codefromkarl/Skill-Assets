# Skills 资产仓库

这是我的个人 skills 仓库，用来统一管理日常在 `~/.claude` 和 `~/.codex` 中长期使用的第一方 skills。

仓库内部按类型分类存放，方便维护、扩展和查找；部署时再扁平同步回本地 skills 目录。

## 目录结构

```text
skills/
├── browser/
│   ├── agent-browser/
│   ├── lightpanda/
│   └── live-browser-attach/
├── desktop/
│   ├── desktop-control-linux-x11/
│   └── remote-ssh-control/
├── docs/
│   ├── get-api-docs/
│   └── readme-bilingual-author/
├── frontend/
│   ├── frontend-debugging/
│   ├── frontend-logic-design/
│   └── ui-ux-pro-max/
├── memory/
│   ├── memory-init/
│   ├── memory-load/
│   ├── memory-save/
│   ├── migration-context/
│   ├── project-memory-hub/
│   └── repo-search/
├── orchestration/
│   ├── stardrifter-orchestration/
│   └── taskplane/
├── search-visibility/
│   ├── geo/
│   ├── geo-audit/
│   ├── geo-brand-mentions/
│   ├── geo-citability/
│   ├── geo-compare/
│   ├── geo-content/
│   ├── geo-crawlers/
│   ├── geo-llmstxt/
│   ├── geo-platform-optimizer/
│   ├── geo-proposal/
│   ├── geo-prospect/
│   ├── geo-report/
│   ├── geo-report-pdf/
│   ├── geo-schema/
│   ├── geo-technical/
│   └── seo/
└── workflow/
    ├── code-refactor/
    ├── command-guide/
    ├── executing-plans/
    ├── finishing-a-development-branch/
    ├── subagent-driven-development/
    ├── systematic-debugging/
    ├── test-driven-development/
    └── verification-before-completion/
```

## Skills 类型与作用

### `browser`

这一类负责浏览器能力，包括页面访问、交互、抓取、登录态复用和轻量浏览器运行时。

| Skill | 作用 |
| --- | --- |
| `agent-browser` | 通用浏览器自动化 skill，用于打开网页、抓取页面、点击元素、填写表单、截图、测试 Web 应用。 |
| `lightpanda` | 轻量级无头浏览器能力，适合处理动态页面抓取、内容提取和监控类任务。 |
| `live-browser-attach` | 复用本机已经登录的 Chrome/Chromium/Brave 会话，避免重新登录。 |

### `desktop`

这一类负责浏览器之外的系统交互，一个偏本机桌面控制，一个偏远程终端控制。

| Skill | 作用 |
| --- | --- |
| `desktop-control-linux-x11` | 在 Linux/X11 环境中执行鼠标键盘控制、截图反馈、窗口与 GUI 故障排查。 |
| `remote-ssh-control` | 使用 SSH 进行远程命令执行、跳板机多跳、批量远程运维和日志采集。 |

### `docs`

这一类负责文档生产和外部文档获取。

| Skill | 作用 |
| --- | --- |
| `get-api-docs` | 在接入第三方 API、SDK 或库之前，先获取最新官方文档，避免凭记忆猜接口。 |
| `readme-bilingual-author` | 编写、重写或同步 README、README.en.md、README.zh-CN.md。 |

### `frontend`

这一类面向前端质量和体验，分别覆盖调试、逻辑设计和视觉实现。

| Skill | 作用 |
| --- | --- |
| `frontend-debugging` | 系统化定位 CSS、样式、生效链路、布局和浏览器表现问题，并要求验证闭环。 |
| `frontend-logic-design` | 审查信息架构、导航层级、容器选型、交互一致性和页面逻辑是否合理。 |
| `ui-ux-pro-max` | 提供更完整的 UI/UX 设计与实现能力，包括风格、字体、配色、动效、布局和组件体验。 |

### `memory`

这一类负责项目记忆、项目检索和迁移上下文，是“先理解再执行”的基础设施。

| Skill | 作用 |
| --- | --- |
| `memory-init` | 在新项目或结构变化后初始化项目记忆。 |
| `memory-load` | 在分析前加载已有项目记忆，减少重复探索。 |
| `memory-save` | 在开发完成后把稳定知识写回记忆系统。 |
| `migration-context` | 处理旧系统到新系统的迁移映射、保留与重构边界判断。 |
| `project-memory-hub` | 项目记忆主入口，负责分析前读取、分析中校验、开发后回写。 |
| `repo-search` | 用于仓库级语义检索、实现定位、测试发现和影响范围分析。 |

### `orchestration`

这一类负责长流程、多任务和控制面编排。

| Skill | 作用 |
| --- | --- |
| `stardrifter-orchestration` | 面向 `stardrifter-orchestration-mvp` 控制面仓库的专用操作、诊断和恢复。 |
| `taskplane` | 使用 Taskplane 作为长任务控制面，处理任务执行、恢复、重规划和验证。 |

### `search-visibility`

这一类负责网站在搜索引擎、AI 搜索和答案引擎中的可见性分析、优化和交付。

| Skill | 作用 |
| --- | --- |
| `geo` | GEO 总入口，负责 AI 搜索可见性分析与整体编排。 |
| `geo-audit` | 对网站进行完整 GEO 审计，输出分数、问题和行动建议。 |
| `geo-brand-mentions` | 分析品牌在 Reddit、YouTube 等平台上的提及和权威度。 |
| `geo-citability` | 评估页面内容是否容易被 AI 引用，并给出改写建议。 |
| `geo-compare` | 对比两次 GEO 审计结果，生成阶段性进展报告。 |
| `geo-content` | 评估内容质量、E-E-A-T 和 AI 引用友好度。 |
| `geo-crawlers` | 检查 AI crawler 的访问权限和抓取限制。 |
| `geo-llmstxt` | 分析、校验或生成 `llms.txt`。 |
| `geo-platform-optimizer` | 针对 ChatGPT、Perplexity、Gemini、Google AI Overviews 等平台分别优化。 |
| `geo-proposal` | 基于审计结果生成客户提案。 |
| `geo-prospect` | 管理 GEO 业务的潜在客户和销售流程。 |
| `geo-report` | 生成面向客户交付的 GEO 报告。 |
| `geo-report-pdf` | 将 GEO 审计结果输出为 PDF 报告。 |
| `geo-schema` | 检测、验证和生成适合 AI 可发现性的结构化数据。 |
| `geo-technical` | 从技术 SEO/GEO 角度检查性能、抓取、索引、SSR 和安全等基础项。 |
| `seo` | 传统 SEO 总入口，覆盖技术 SEO、内容、结构化数据、页面与仓库 SEO。 |

### `workflow`

这一类负责开发流程标准化、调试约束、重构和完成前验证。

| Skill | 作用 |
| --- | --- |
| `code-refactor` | 用于低风险、可验证的重构和技术债治理。 |
| `command-guide` | 作为 Claude Code Workflow 的命令导航和工作流入口。 |
| `executing-plans` | 用于执行已经明确写好的计划。 |
| `finishing-a-development-branch` | 在开发完成后指导如何收尾、整理和合并分支。 |
| `subagent-driven-development` | 将独立任务拆给多个 agent 并行推进。 |
| `systematic-debugging` | 在修 bug 前先做系统化诊断，而不是直接试错。 |
| `test-driven-development` | 在功能开发和 bugfix 前建立 TDD 工作方式。 |
| `verification-before-completion` | 在宣称完成前强制进行验证，避免无证据完成。 |

## 使用方式

### 同步本机 skills 到仓库

```bash
./sync-skills.sh
```

### 从仓库部署到本机

```bash
./deploy-skills.sh
```

### 重新生成索引

```bash
python3 generate-index.py
```

## 相关文件

| 文件 | 作用 |
| --- | --- |
| `README.md` | 仓库说明、技能分类和目录结构。 |
| `SKILLS_INDEX.md` | 自动生成的技能索引。 |
| `sync-skills.sh` | 从本机同步 skills 到仓库。 |
| `deploy-skills.sh` | 从仓库部署 skills 到本机。 |
| `generate-index.py` | 生成技能索引文件。 |
