# Skills 依赖关系

本文档记录 skills 之间的依赖关系和调用链。

## 依赖图

```mermaid
graph TD
    A[agent-browser] --> B[Bash]
    C[command-guide] --> D[Read/Write]
    E[desktop-control-linux-x11] --> F[X11/xdotool]
    G[frontend-debugging] --> H[Browser DevTools]
```

## Skills 调用关系

### agent-browser
- **依赖工具**: Bash, npx
- **被调用**: 当需要浏览器自动化时
- **调用其他**: 无

### command-guide
- **依赖工具**: Read, Write, Python
- **被调用**: 当需要查询命令文档时
- **调用其他**: 无

### desktop-control-linux-x11
- **依赖工具**: xdotool, pyautogui, X11
- **被调用**: 当需要桌面控制时
- **调用其他**: 无

### frontend-debugging
- **依赖工具**: Browser, DevTools
- **被调用**: 当需要调试前端问题时
- **调用其他**: 可能调用 agent-browser

## 工具依赖

| Skill | 必需工具 | 可选工具 |
|-------|---------|---------|
| agent-browser | npx, node | playwright |
| command-guide | python3 | - |
| desktop-control-linux-x11 | xdotool, X11 | pyautogui |
| frontend-debugging | browser | - |

## 安装依赖

### agent-browser
```bash
npm install -g agent-browser
# 或
npx agent-browser --help
```

### desktop-control-linux-x11
```bash
sudo apt install xdotool
pip install pyautogui
```

### command-guide
```bash
# 无需额外安装，使用系统 Python
python3 --version
```

## 冲突检测

目前没有检测到 skills 之间的冲突。

## 更新历史

- 2026-03-07: 初始版本，记录 4 个 skills 的依赖关系
