---
name: readme-bilingual-author
description: "Write or improve a repository README and its English/Chinese counterpart. Use when asked to create, rewrite, polish, translate, or synchronize README.md, README.en.md, or README.zh-CN.md based on the real repo structure, install/run commands, demo links, screenshots, badges, contribution guide, and project positioning."
---

# README Bilingual Author

为仓库编写、重写或升级 `README.md` 及其中英文对应版本的 skill。

目标不是“把信息写全”，而是交付一份**像仓库首页而不是内部备忘录**的 README。

## 核心原则

- README 是仓库首页，不是命令堆栈或设计草稿。
- 先回答“这是什么、给谁用、为什么值得继续看”，再讲安装和细节。
- 只写能从仓库事实验证的信息；没有事实就省略，不要脑补。
- 对工具型、平台型、基础设施型仓库，首页必须有明显的首屏组织，而不是从安装命令开头。

## 非协商约束

以下约束默认必须满足。缺一项，就不应宣称 README 已完成。

### 1. 先定仓库类型，再写

在动笔前，必须先判断当前仓库属于哪类：

- CLI / 开发工具
- 基础设施 / 平台 / 控制面
- SDK / Library
- Web / App / Dashboard
- 内部仓库但仍需要正式入口页

如果类型没定，章节就容易错位。

### 2. 先做事实盘点，再写

至少核对这些来源：

- 现有 `README*`
- `docs/` 导航和核心设计文档
- `package.json` / `pyproject.toml` / `Cargo.toml` / `go.mod`
- CLI `--help`
- 配置示例、环境变量、启动脚本
- 测试入口与主要验证命令
- 截图、架构图、GIF、Logo、徽章可用性
- `LICENSE*`

不要跳过这一步直接写。

### 3. 首屏必须像首页

对公开仓库、工具型仓库、平台型仓库，默认优先提供：

- 标题
- 一句话定位
- 关键词或副标题
- 快捷链接
- 有信息价值的徽章或视觉材料

如果仓库没有可用截图，优先考虑：

- 架构图
- 流程图
- 简化版 mermaid

### 4. 第一屏不能先讲内部黑话

首屏和前两个章节里，不要把读者扔进内部术语堆：

- `projection`
- `governance sync`
- `story runner`
- `event log`
- 各种模块名、表名、目录名

这些内容只能在读者已知道“项目做什么”之后再展开。

### 5. 文档要做读者分流

如果仓库已有 `docs/`，README 必须提供清晰入口，例如：

- Quick Start
- Docs
- Architecture
- CLI
- Deployment

不要让用户只能从第一行往下通读。

### 6. 缺失事实时，省略，不要编

不要编造：

- 在线 Demo
- 截图
- Star 数、下载量、覆盖率
- License
- 发布状态
- CI / 包管理入口

如果没有，就不要放。

## 何时使用

这些场景必须使用本 skill：

- 用户要求“写 README”“优化 README”“重写仓库说明”
- 用户要求补英文版或中文版 README
- 用户要求同步 `README.md` 与 `README.en.md` / `README.zh-CN.md`
- 用户要求把 README 改成可直接提交的正式版本

## 工作流

按以下顺序执行，不要跳步。

### 第 1 步：仓库画像

先产出 4 个判断：

1. 这是哪类仓库
2. 主要读者是谁
3. 他们最先关心什么
4. README 首页不该承载什么

没有这 4 个判断，不要开写。

### 第 2 步：事实收集

最少收集这些结果：

- 项目一句话定位
- 目标用户 / 使用场景
- 技术栈
- 安装与运行方式
- 配置入口
- 关键 CLI / API / 工作流
- 文档入口
- 可复用视觉材料
- License 状态

如果缺少视觉材料，明确记为“无现成素材”，而不是忽略。

### 第 3 步：设计首屏

首屏至少要让用户在 10 秒内知道：

- 项目是什么
- 它解决什么问题
- 我下一步点哪里

对工具型 / 平台型仓库，推荐首屏顺序：

1. 标题区
2. 为什么需要它
3. 适用场景
4. 核心能力或亮点
5. 快速开始

不要默认：

1. 安装
2. 配置表
3. 命令大全

### 第 4 步：选择章节

根据仓库类型选章节。优先参考：

- `references/section-map.md`
- `references/principles.md`

如果是工具 / 平台 / 基础设施仓库，通常应包含：

- 标题区
- 项目简介
- 为什么需要 / 适用场景
- 核心能力 / 亮点
- 快速开始
- 文档入口
- 当前状态 / License / 限制

### 第 5 步：写 README

写作要求：

- 先价值，再细节
- 先用户语言，再内部实现
- 段落短，可扫描
- 命令、路径、环境变量可复制
- 技术深水区优先外链到 `docs/`

### 第 6 步：双语同步

如果仓库已有另一语言 README，或用户明确要求双语：

- 同步更新另一语言版本
- 保证命令、路径、链接、文件名一致
- 做语义对齐，不做机械直译

如果用户只要求单文件更新，可以只改目标文件，但要避免破坏现有双语互链。

### 第 7 步：强制验收

完成前必须过这张清单：

- 首屏 10 秒内能看懂项目用途
- 第一屏不是从安装命令开始
- 有清晰的 Quick Start / Docs / Architecture 分流
- 没有明显内部黑话先于价值说明
- 安装、配置、启动命令都来自仓库事实
- 没有伪造素材、徽章、License、Demo
- 长技术细节已下沉，而不是堆在首页
- 如果仓库适合展示型首页，标题区具备展示性
- 如果仓库已有另一语言 README，本次已同步或明确不在范围内

## 红线

以下情况视为 skill 使用失败：

- README 仍像内部设计笔记
- 一开头就是安装步骤
- 首屏没有目标用户和价值说明
- 充满模块名、表名、内部术语
- 只有“功能列表”，没有“为什么存在”
- 把长命令手册直接堆在首页

## 推荐骨架

默认先考虑这个顺序，再按仓库事实裁剪：

1. 标题区
2. 项目简介
3. 为什么需要 / 适用场景
4. 核心能力 / 亮点
5. 架构图或流程图
6. 快速开始
7. 文档入口
8. 当前状态 / 注意事项 / License

## 参考文件

- `references/principles.md`
  - 何时读：需要判断信息优先级、首屏语气、视觉策略时
- `references/section-map.md`
  - 何时读：需要按仓库类型选择章节时
- `assets/README.zh-CN.template.md`
  - 何时读：需要中文正式骨架时
- `assets/README.en.template.md`
  - 何时读：需要英文正式骨架时
