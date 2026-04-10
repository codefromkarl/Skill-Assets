---
name: remote-ssh-control
description: 使用 SSH 在本地终端远程执行命令、批量操控设备、通过跳板机多跳执行、采集日志并做无交互自动化。用户提到“远程控制设备”“SSH执行命令”“批量远程运维”“在SSH里操控其他设备”时使用。
---

# Remote SSH Control

仅使用 SSH 方式进行远程操控，不使用图形远控方案。

## 执行原则

- 优先无交互执行：总是加 `-o BatchMode=yes -o ConnectTimeout=8`。
- 优先一次性命令：使用 `ssh host 'cmd /c "..."'` 或 `ssh host 'bash -lc "..."'`。
- 优先可复现：把远程命令写成单行模板，避免手动会话步骤。
- 优先可诊断：命令末尾输出关键日志（`type` / `Get-Content -Tail` / `tail -n`）。
- 避免伪交互：不要用管道盲喂输入（如 `echo Y|`）驱动菜单，优先参数模式。

## 常用模板

### 1. 远程 Windows 执行 `cmd`

```bash
ssh -o BatchMode=yes -o ConnectTimeout=8 USER@HOST 'cmd /c "cd /d C:\\Path\\To\\Repo && your_command"'
```

### 2. 远程 Windows 执行 PowerShell

```bash
ssh -o BatchMode=yes -o ConnectTimeout=8 USER@HOST "powershell -NoProfile -Command \"Get-Process | Select-Object -First 5\""
```

### 3. 远程 Linux 执行命令

```bash
ssh -o BatchMode=yes -o ConnectTimeout=8 USER@HOST 'bash -lc "cd /path/to/project && your_command"'
```

### 4. 跳板机二跳执行

```bash
ssh -o BatchMode=yes -o ConnectTimeout=8 USER_A@HOST_A 'ssh -o BatchMode=yes -o ConnectTimeout=8 USER_B@HOST_B "hostname && whoami"'
```

### 5. 批量主机执行

```bash
for h in 192.168.1.10 192.168.1.11; do
  ssh -o BatchMode=yes -o ConnectTimeout=8 "user@$h" 'cmd /c "hostname"'
done
```

### 6. 通过跳板机（ProxyJump）

```bash
ssh -J JUMP_USER@JUMP_HOST -o BatchMode=yes -o ConnectTimeout=8 TARGET_USER@TARGET_HOST 'bash -lc "hostname && whoami"'
```

## 交互菜单注意事项

- 优先命令参数直达功能（例如 `--decrypt-only`），不要先进入菜单再选项。
- 如果脚本默认进入菜单，优先改脚本或加 `--non-interactive`/环境变量，不要依赖 `echo 1|` 之类输入。
- 若必须临时喂输入，先确认输入顺序稳定，再加超时与日志；执行后需核对是否出现 `Invalid option` 循环。
- 对会 `pause` 的脚本，统一加无交互开关（例如 `--no-pause` 或环境变量），避免 SSH 会话挂住。

## 代理与网络注意事项

- SSH 代理分两类：`跳板机`（推荐 `-J`）和 `HTTP/SOCKS 代理`（用 `ProxyCommand`）。
- `~/.ssh/config` 推荐配置：

```sshconfig
Host target-via-jump
    HostName 10.0.0.20
    User admin
    ProxyJump jump-user@jump-host
    ServerAliveInterval 30
    ServerAliveCountMax 3
```

- 走 HTTP 代理时可用：

```sshconfig
Host target-via-http-proxy
    HostName 10.0.0.20
    User admin
    ProxyCommand nc -X connect -x 127.0.0.1:7890 %h %p
```

- 区分“SSH 连通”与“远端下载连通”：SSH 成功不代表远端 `pip/apt` 可联网。远端下载失败时单独设置远端代理环境变量。
- 批量执行时对每台主机保留独立日志，避免代理抖动导致结果混淆。

## Windows 命令细节

- `cmd /c` 下链式执行用 `&&`。
- 路径切盘符必须 `cd /d`。
- 设置环境变量建议无空格拼接：

```cmd
set KEY=value&& set OTHER=v2&& your_command
```

## 日志采集模板

### Windows

```bash
ssh USER@HOST 'cmd /c "type C:\\Path\\to\\app.log"'
```

### Linux

```bash
ssh USER@HOST 'bash -lc "tail -n 200 /path/to/app.log"'
```

## 故障排查最小闭环

- 先跑主命令，拿退出码与标准输出。
- 再拉日志尾部。
- 如果有交互阻塞，改成参数化无交互模式（环境变量 + 命令参数）。
- 如果仍失败，执行“单组件探针命令”缩小范围（例如仅提钥、仅解密、仅分析）。
- 如果怀疑代理问题，先做三步探针：`ssh 连通`、`远端 DNS`、`远端目标端口连通`。

## 输出要求

给用户返回：

1. 实际执行的 SSH 命令。
2. 关键输出摘要（成功/失败、错误行、退出码）。
3. 下一条可直接复制执行的命令。
