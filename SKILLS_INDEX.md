# Skills 索引
> 最后更新: 2026-04-10 10:04:56

## 概览
本文档按分类列出仓库内的所有第一方 skills，并给出描述、路径和文件规模。

---

## browser

### agent-browser

Browser automation CLI for AI agents. Use when the user needs to interact with websites, including navigating pages, filling forms, clicking buttons, taking screenshots, extracting data, testing web apps, or automating any browser task. Triggers include requests to "open a website", "fill out a form", "click a button", "take a screenshot", "scrape data from a page", "test this web app", "login to a site", "automate browser actions", or any task requiring programmatic web interaction.

**路径**: `skills/browser/agent-browser/`

**文件数**: 11

---

### lightpanda

Lightpanda headless browser for content fetching, data extraction, and web monitoring. Use when curl/WebFetch fails on JS-rendered pages, when scraping dynamic content, or when interacting with websites. Supports fetch (html/markdown/semantic_tree), MCP tools (20 tools), and CDP server mode. 9x faster than Chrome, 16x less memory.

**路径**: `skills/browser/lightpanda/`

**文件数**: 3

---

### live-browser-attach

复用当前已经登录的 Chrome/Chromium/Brave 浏览器会话。用户提到“直接连接我当前打开的浏览器”“不要重新登录”“复用当前登录态”“接管现有 tab”“attach 到现有浏览器”“reuse logged-in browser”“connect to existing Chrome/CDP”时使用。默认优先附着现有浏览器，而不是新开隔离会话。

**路径**: `skills/browser/live-browser-attach/`

**文件数**: 1

---


## desktop

### desktop-control-linux-x11

Linux/X11 computer-use workflow for GPT-driven mouse-keyboard control with screenshot feedback, action execution, and GUI troubleshooting. Use when tasks require the `computer` tool, Linux desktop input injection, X11/`DISPLAY` handling, `xdotool` or `pyautogui` execution, or diagnosis of focus, scroll, clipboard, upload, and window-manager issues in desktop automation.

**路径**: `skills/desktop/desktop-control-linux-x11/`

**文件数**: 4

---

### remote-ssh-control

使用 SSH 在本地终端远程执行命令、批量操控设备、通过跳板机多跳执行、采集日志并做无交互自动化。用户提到“远程控制设备”“SSH执行命令”“批量远程运维”“在SSH里操控其他设备”时使用。

**路径**: `skills/desktop/remote-ssh-control/`

**文件数**: 2

---


## docs

### get-api-docs

Use this skill when you need documentation for a third-party library, SDK, or API before writing code that uses it — for example, "use the OpenAI API", "call the Stripe API", "use the Anthropic SDK", "query Pinecone", or any time the user asks you to write code against an external service and you need current API reference. Fetch the docs with chub before answering, rather than relying on training knowledge.

**路径**: `skills/docs/get-api-docs/`

**文件数**: 1

---

### readme-bilingual-author

Write or improve a repository README and its English/Chinese counterpart. Use when asked to create, rewrite, polish, translate, or synchronize README.md, README.en.md, or README.zh-CN.md based on the real repo structure, install/run commands, demo links, screenshots, badges, contribution guide, and project positioning.

**路径**: `skills/docs/readme-bilingual-author/`

**文件数**: 6

---


## frontend

### frontend-debugging

系统化的CSS/前端问题诊断和修复流程，强制闭环验证

**路径**: `skills/frontend/frontend-debugging/`

**文件数**: 1

---

### frontend-logic-design

前端逻辑化设计审查与修正。当用户觉得界面'不对劲'、'没逻辑'、'不符合直觉'、'交互不一致'、'信息层级混乱'时使用。运用 MECE、渐进式披露、施耐德曼法则等方法论系统性诊断和修正前端信息架构。

**路径**: `skills/frontend/frontend-logic-design/`

**文件数**: 5

---

### ui-ux-pro-max

UI/UX design intelligence. 50 styles, 21 palettes, 50 font pairings, 20 charts, 9 stacks (React, Next.js, Vue, Svelte, SwiftUI, React Native, Flutter, Tailwind, shadcn/ui). Actions: plan, build, create, design, implement, review, fix, improve, optimize, enhance, refactor, check UI/UX code. Projects: website, landing page, dashboard, admin panel, e-commerce, SaaS, portfolio, blog, mobile app, .html, .tsx, .vue, .svelte. Elements: button, modal, navbar, sidebar, card, table, form, chart. Styles: glassmorphism, claymorphism, minimalism, brutalism, neumorphism, bento grid, dark mode, responsive, skeuomorphism, flat design. Topics: color palette, accessibility, animation, layout, typography, font pairing, spacing, hover, shadow, gradient. Integrations: shadcn/ui MCP for component search and examples.

**路径**: `skills/frontend/ui-ux-pro-max/`

**文件数**: 3

---


## memory

### memory-init

Initialize project memory via ContextWeaver hub. Scans project structure, reads key docs, registers project and saves module memories. Use on first session or when project structure changes. Delegates to project-memory-hub workflow.

**路径**: `skills/memory/memory-init/`

**文件数**: 1

---

### memory-load

Load project memory from ContextWeaver hub before analysis. Retrieves existing module knowledge and project context. Delegates to project-memory-hub Phase 1 workflow.

**路径**: `skills/memory/memory-load/`

**文件数**: 1

---

### memory-save

Save module knowledge to ContextWeaver hub after development. Extracts stable conclusions about a module and writes to ContextWeaver. Delegates to project-memory-hub Phase 3 workflow.

**路径**: `skills/memory/memory-save/`

**文件数**: 1

---

### migration-context

Use when the task is fundamentally about legacy-to-target migration reasoning rather than immediate code lookup. Triggers include old→new domain mapping, old module → new module routing, preserve-vs-redesign decisions, migration baselines, known gaps, and reusable migration workflows.

**路径**: `skills/memory/migration-context/`

**文件数**: 1

---

### project-memory-hub

Project memory hub workflow. Use before project analysis to retrieve existing module knowledge and project context, and after validated code changes to persist updated memory back to ContextAtlas.

**路径**: `skills/memory/project-memory-hub/`

**文件数**: 1

---

### repo-search

Use when the task requires repo-wide semantic code retrieval, implementation lookup, test discovery, API/repository/projection/consumer navigation, or broad codebase exploration. Triggers include "where is this implemented", "which files should I inspect first", "what tests cover this", "what code is affected", and "find related code".

**路径**: `skills/memory/repo-search/`

**文件数**: 1

---


## orchestration

### stardrifter-orchestration

Use when working with /home/yuanzhi/Develop/tools/stardrifter-orchestration-mvp to inspect or operate the PostgreSQL-backed control plane, explain the repo workflow, check task progress, recover blocked work, or run supervisor/story/worker loops.

**路径**: `skills/orchestration/stardrifter-orchestration/`

**文件数**: 2

---

### taskplane

Use Taskplane as the control plane for long-running engineering work. Trigger when starting substantial coding tasks, resuming interrupted work, checking orchestration/session state, evaluating thresholds, or deciding whether to continue, verify, replan, or escalate.

**路径**: `skills/orchestration/taskplane/`

**文件数**: 1

---


## search-visibility

### geo

GEO-first SEO analysis tool. Optimizes websites for AI-powered search engines (ChatGPT, Claude, Perplexity, Gemini, Google AI Overviews) while maintaining traditional SEO foundations. Performs full GEO audits, citability scoring, AI crawler analysis, llms.txt generation, brand mention scanning, platform-specific optimization, schema markup, technical SEO, content quality (E-E-A-T), and client-ready GEO report generation. Use when user says "geo", "seo", "audit", "AI search", "AI visibility", "optimize", "citability", "llms.txt", "schema", "brand mentions", "GEO report", or any URL for analysis.

**路径**: `skills/search-visibility/geo/`

**文件数**: 32

---

### geo-audit

Full website GEO+SEO audit with parallel subagent delegation. Orchestrates a comprehensive Generative Engine Optimization audit across AI citability, platform analysis, technical infrastructure, content quality, and schema markup. Produces a composite GEO Score (0-100) with prioritized action plan.

**路径**: `skills/search-visibility/geo-audit/`

**文件数**: 1

---

### geo-brand-mentions

Brand mention and authority scanner for AI visibility. Analyzes brand presence across platforms that AI models rely on for entity recognition and citation decisions. Produces a Brand Authority Score (0-100) with platform-specific recommendations.

**路径**: `skills/search-visibility/geo-brand-mentions/`

**文件数**: 1

---

### geo-citability

AI citability scoring and optimization. Analyzes web page content to determine how likely AI systems (ChatGPT, Claude, Perplexity, Gemini) are to cite or quote passages from the page. Provides a citability score (0-100) with specific rewrite suggestions.

**路径**: `skills/search-visibility/geo-citability/`

**文件数**: 1

---

### geo-compare

Monthly delta tracking and progress reporting for GEO clients. Compares two GEO audits (baseline vs. current), calculates score improvements across all categories, tracks action item completion, and generates a "here's your progress" client report. Use when user says "compare", "delta", "monthly report", "progress", "confronta", "progressi", "report mensile", or when running a monthly client check-in.

**路径**: `skills/search-visibility/geo-compare/`

**文件数**: 1

---

### geo-content

Content quality and E-E-A-T assessment for AI citability — evaluate experience, expertise, authoritativeness, trustworthiness, and content structure

**路径**: `skills/search-visibility/geo-content/`

**文件数**: 1

---

### geo-crawlers

AI crawler access analysis. Checks robots.txt, meta tags, and HTTP headers to determine which AI crawlers can access the site. Provides a complete access map and recommendations for maximizing AI visibility while maintaining appropriate control.

**路径**: `skills/search-visibility/geo-crawlers/`

**文件数**: 1

---

### geo-llmstxt

Analyzes and generates llms.txt files -- the emerging standard for helping AI systems understand website structure and content. Can validate existing llms.txt files or generate new ones from scratch by crawling the site.

**路径**: `skills/search-visibility/geo-llmstxt/`

**文件数**: 1

---

### geo-platform-optimizer

Platform-specific AI search optimization — audit and optimize for Google AI Overviews, ChatGPT, Perplexity, Gemini, and Bing Copilot individually

**路径**: `skills/search-visibility/geo-platform-optimizer/`

**文件数**: 1

---

### geo-proposal

Auto-generate a professional, client-ready GEO service proposal from audit data. Creates a full proposal in markdown and PDF including executive summary, findings, recommended service packages (Basic/Standard/Premium), pricing, timeline, and terms. Use when user says "proposal", "proposta", "offerta", "preventivo", "generate proposal", or after completing a GEO audit for a prospect.

**路径**: `skills/search-visibility/geo-proposal/`

**文件数**: 1

---

### geo-prospect

CRM-lite for managing GEO agency prospects and clients. Track leads through the full sales pipeline: Lead → Qualified → Proposal Sent → Won → Lost. Store audit history, notes, deal values, and generate pipeline summaries. Use when user says "prospect", "lead", "client", "pipeline", "crm", "nuovo prospect", "aggiungi cliente", or when managing the business side of GEO services.

**路径**: `skills/search-visibility/geo-prospect/`

**文件数**: 1

---

### geo-report

Generate a professional, client-facing GEO report combining all audit results into a single deliverable with scores, findings, and prioritized actions

**路径**: `skills/search-visibility/geo-report/`

**文件数**: 1

---

### geo-report-pdf

Generate a professional PDF report from GEO audit data using ReportLab. Creates a polished, client-ready PDF with score gauges, bar charts, platform readiness visualizations, color-coded tables, and prioritized action plans.

**路径**: `skills/search-visibility/geo-report-pdf/`

**文件数**: 1

---

### geo-schema

Schema.org structured data audit and generation optimized for AI discoverability — detect, validate, and generate JSON-LD markup

**路径**: `skills/search-visibility/geo-schema/`

**文件数**: 1

---

### geo-technical

Technical SEO audit with GEO-specific checks — crawlability, indexability, security, performance, SSR, and AI crawler access

**路径**: `skills/search-visibility/geo-technical/`

**文件数**: 1

---

### seo

Deterministic LLM-first SEO audits for websites, blog posts, and GitHub repositories. Use this when the user asks to "perform SEO analysis", "run SEO audit", "analyze SEO", "check technical SEO", "review schema", "Core Web Vitals", "E-E-A-T", "hreflang", "GEO", "AEO", or GitHub repository SEO optimization. For full/page/repo audits, run bundled scripts for evidence and return prioritized, confidence-labeled fixes.

**路径**: `skills/search-visibility/seo/`

**文件数**: 83

---


## workflow

### code-refactor

通过系统重构改善代码结构、性能和可维护性，并在保持功能不变和最小化风险的前提下推进遗留代码现代化、技术债治理、架构演进、代码异味清理或性能导向的结构优化时使用。Use when performing low-risk, test-backed refactoring, legacy code modernization, debt reduction, structural cleanup, or maintainability/performance improvements without changing behavior.

**路径**: `skills/workflow/code-refactor/`

**文件数**: 2

---

### command-guide

Workflow command guide for Claude Code Workflow (78 commands). Search/browse commands, get next-step recommendations, view documentation, report issues. Triggers "CCW-help", "CCW-issue", "ccw-help", "ccw-issue", "ccw

**路径**: `skills/workflow/command-guide/`

**文件数**: 105

---

### executing-plans

Use when you have a written implementation plan to execute in a separate session with review checkpoints

**路径**: `skills/workflow/executing-plans/`

**文件数**: 1

---

### finishing-a-development-branch

Use when implementation is complete, all tests pass, and you need to decide how to integrate the work - guides completion of development work by presenting structured options for merge, PR, or cleanup

**路径**: `skills/workflow/finishing-a-development-branch/`

**文件数**: 1

---

### subagent-driven-development

Use when executing implementation plans with independent tasks in the current session

**路径**: `skills/workflow/subagent-driven-development/`

**文件数**: 4

---

### systematic-debugging

Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes

**路径**: `skills/workflow/systematic-debugging/`

**文件数**: 11

---

### test-driven-development

Use when implementing any feature or bugfix, before writing implementation code

**路径**: `skills/workflow/test-driven-development/`

**文件数**: 2

---

### verification-before-completion

Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verification commands and confirming output before making any success claims; evidence before assertions always

**路径**: `skills/workflow/verification-before-completion/`

**文件数**: 1

---


## 统计信息

- **分类数**: 8
- **Skills 总数**: 42
- **总文件数**: 302
