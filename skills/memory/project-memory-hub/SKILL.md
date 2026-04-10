---
name: project-memory-hub
description: "Project memory hub workflow. Use before project analysis to retrieve existing module knowledge and project context, and after validated code changes to persist updated memory back to ContextAtlas."
allowed-tools:
  - Read
  - Glob
  - mcp__contextatlas__find_memory
  - mcp__contextatlas__record_memory
  - mcp__contextatlas__get_dependency_chain
  - mcp__contextatlas__get_project_profile
  - mcp__contextatlas__load_module_memory
  - mcp__contextatlas__manage_projects
  - mcp__contextatlas__codebase_retrieval
---

# Project Memory Hub

这是**项目记忆中枢 workflow skill**，不是单纯的“开发后记录器”。

当前存储模型：项目记忆主存储为 `~/.contextatlas/memory-hub.db`（SQLite）；`.project-memory/` 仅作为历史兼容导入源。

它承担三段职责：

1. **分析前读取**：在项目分析、模块理解、影响范围判断之前，优先读取已有项目记忆。
2. **分析中校验**：将已有记忆与当前代码结构对照，识别仍然有效的信息、已经过时的结论、以及需要补查的空白。
3. **开发后回写**：在功能开发、重构或复杂 bug 修复完成并验证后，把新确认的稳定知识写回 ContextAtlas Memory Hub。

---

## 何时使用

### 分析前必须优先使用

- ✅ 新接手一个项目或新会话进入项目时
- ✅ 用户要求“分析当前项目”“看看这个模块是做什么的”“先理解结构”时
- ✅ 在做架构分析、重构评估、影响范围分析之前
- ✅ 在深入搜索代码前，先确认是否已有可复用的模块记忆

### 分析中应当继续使用

- ✅ 需要核对已有记忆是否仍然与当前代码一致时
- ✅ 需要理解模块边界、依赖链、入口文件、API 关系时
- ✅ 需要判断“当前代码是否偏离了历史设计意图”时

### 开发后必须使用

- ✅ 完成一个新模块/功能开发后
- ✅ 重构了重要组件后
- ✅ 修复了复杂 bug 后
- ✅ 用户明确说“保存记忆”“记录下来”“remember this”时

---

## 触发词

### 分析 / 读取类触发词

- "analyze project"
- "project overview"
- "load project memory"
- "before analysis"
- "项目分析前"
- "先看项目记忆"
- "读取项目记忆"
- "这个模块之前是干什么的"
- "当前项目有哪些模块"

### 记录 / 回写类触发词

- "save memory"
- "record this"
- "remember this"
- "remember this module"
- "开发完成记录"
- "保存到记忆"
- "记住这个模块"

---

## 核心流程

### Phase 1: 分析前先读取记忆

目标：在大规模读代码前，先获取已有项目知识，避免重复探索。

优先执行：

1. 获取项目级上下文
2. 查找目标模块或相关关键词的已有记忆
3. 提取已有的职责、入口、依赖、数据流、API、关键模式

可用工具：

- `mcp__contextatlas__get_project_profile`
- `mcp__contextatlas__find_memory`
- `mcp__contextatlas__load_module_memory`
- `mcp__contextatlas__get_dependency_chain`
- `mcp__contextatlas__codebase_retrieval`
- `Read` / `Glob`（仅在需要核对具体文件时）

示例思路：

- 先调用 `mcp__contextatlas__find_memory`，查询 `auth`
- 再调用 `mcp__contextatlas__find_memory`，按模块名或关键词查询 `SearchService`
- 如果命中不足，再用 `mcp__contextatlas__codebase_retrieval` 对当前代码做语义补检索

此阶段产出：

- 已存在的模块知识摘要
- 值得优先阅读的文件/目录
- 需要进一步验证的历史结论

### Phase 2: 分析中对照代码校验记忆

目标：防止把旧记忆当成当前事实，确保分析结论有代码证据支撑。

执行方式：

1. 读取关键文件，确认模块职责和导出
2. 对照记忆中的入口、依赖、路由、数据流是否仍然成立
3. 标记三类结果：
   - **仍然有效**
   - **已经过时**
   - **尚未覆盖，需要补充**

这一阶段要求：

- 不把记忆当成最终事实
- 记忆用于缩小搜索范围，不替代代码验证
- 如果代码与记忆冲突，以当前代码和验证结果为准

### Phase 3: 开发后回写稳定知识

目标：把这次工作中新确认的、可复用的模块知识沉淀下来。

执行前提：

- 代码改动已经完成
- 相关验证已经通过
- 记录的是**稳定结论**，不是临时猜测

记录流程：

1. 识别刚刚开发/修改的模块
2. 提取模块信息：
   - 模块名称
   - 相关文件列表
   - 模块职责
   - exports
   - imports
   - endpoints（如有）
   - dir
3. 将信息写入或更新到 Memory Hub
4. 验证可检索性

---

## 分析前的标准动作

当用户要求“分析项目/模块”时，默认遵循以下顺序：

1. **先查记忆**：是否已有项目级/模块级信息
2. **再查代码**：用文件阅读和检索验证记忆
3. **再形成结论**：明确哪些来自已有记忆，哪些来自当前代码验证
4. **必要时更新记忆**：如果分析中确认了稳定的新结构或修正，等相关工作结束后回写

一句话原则：**先读，再证，再写。**

---

## 开发后的标准动作

当功能开发、重构或复杂 bug 修复完成后：

1. 确认本次改动涉及的稳定模块边界
2. 提取新增或变化后的职责、依赖、导出、端点、关键模式
3. 只记录稳定、可复用、可检索的知识
4. 验证记录成功，确保后续分析能先用到这份记忆

---

## 记录原则

**必须记录：**

- ✅ 新的 Service / Module / Controller
- ✅ 核心工具类 / 函数
- ✅ 数据结构 / 类型定义
- ✅ API 端点 / 路由
- ✅ 已确认的模块职责变化
- ✅ 关键依赖关系或数据流变化

**不需要记录：**

- ❌ 简单的配置修改
- ❌ 纯样式 / CSS 变更
- ❌ 纯测试文件变更（测试架构本身除外）
- ❌ 临时 / 实验性代码
- ❌ 未验证的猜测或一次性调试结论

---

## 记忆字段说明

| 字段 | 说明 | 示例 |
|------|------|------|
| `name` | 模块名 | `AuthService` |
| `responsibility` | 职责描述 | "处理用户认证和 JWT 令牌管理" |
| `dir` | 源码目录 | `src/auth` |
| `files` | 相关文件 | `src/auth/auth.service.ts` |
| `exports` | 导出符号 | `AuthService, AuthConfig` |
| `imports` | 依赖模块 | `ConfigService, Logger` |
| `endpoints` | API 端点 | `POST /auth/login` |

---

## 示例

### 示例 1：分析前先查项目记忆

用户："帮我分析一下这个搜索模块"

执行流程：

1. 先查 `SearchService` 或 `search` 的已有记忆
2. 获取职责、依赖、数据流、关键文件
3. 再去读关键代码验证这些信息是否仍然成立
4. 输出分析结论，并明确哪些是记忆、哪些是代码验证结果

### 示例 2：开发完认证模块后回写记忆

用户："我刚刚完成了 AuthService 的实现"

执行流程：

1. 识别模块：`AuthService`
2. 读取文件：`src/auth/auth.service.ts`
3. 提取信息：
   - exports: `AuthService, AUTH_CONFIG`
   - imports: `ConfigService, JwtService`
   - responsibility: "处理用户登录、登出和 JWT 令牌刷新"
4. 记录或更新到 ContextAtlas Memory Hub
5. 验证后续可被 `find_memory` 或相关检索流程命中

---

## 项目 ID 获取

如果不知道项目 ID，优先调用 `mcp__contextatlas__manage_projects`，参数为 `action: "list"`。

如果本地 CLI 可用，也可以执行：

```bash
contextatlas hub:list-projects
```

---

## 注意事项

1. **先读取，再探索** —— 项目分析前优先看已有记忆，不要一开始就全仓库盲搜
2. **记忆不是事实本身** —— 一切结论都必须由当前代码验证
3. **只沉淀稳定知识** —— 不要把临时猜测写进记忆库
4. **及时回写** —— 开发完成后尽快更新，避免分析阶段拿到过期记忆
5. **保证可检索** —— 使用清晰的模块命名、职责表述和目录信息
