# Day8 VPN Tools

Day8 VPN 管理工具集，基于 sing-box 的 VPN/代理客户端管理脚本。

## 文件说明

| 文件 | 用途 |
|------|------|
| `day8_manager.ps1` | 主控脚本：启动/停止/重启/状态/登录信息 |
| `day8_check.ps1` | 快速健康检查：端口监听 + 进程状态 |
| `wpad_server.py` | WPAD HTTP 服务器，为局域网设备提供 PAC 自动代理配置 |
| `wpad.dat` | PAC 代理自动配置文件（GFW 域名走代理、国内直连） |

## 用法

### day8_manager.ps1

```powershell
# 查看状态
powershell -File day8_manager.ps1 -Action status

# 启动 VPN
powershell -File day8_manager.ps1 start

# 停止 VPN
powershell -File day8_manager.ps1 stop

# 重启 VPN
powershell -File day8_manager.ps1 restart

# 查看登录信息
powershell -File day8_manager.ps1 login
```

### day8_check.ps1

```powershell
powershell -File day8_check.ps1
```

输出示例：
```
Port 1088 : LISTENING on 127.0.0.1
Port 1089 : CLOSED
Day8Svc: PID 1234
Day8.exe: PID 5678
```

### WPAD 服务器

```bash
# 启动（监听 8080 端口）
python3 wpad_server.py

# 通过 portproxy 暴露到局域网 80 端口（需管理员权限）
netsh interface portproxy add v4tov4 listenaddress=0.0.0.0 listenport=80 connectaddress=127.0.0.1 connectport=8080
```

## 架构

```
Day8Svc (Windows 服务)  ←→  Day8.exe (GUI 托盘)
       ↓
  127.0.0.1:1088 (HTTP 代理)
       ↓
  WSL: curl -x http://$WSL_HOST:1088 ...
```

- **Day8Svc**: Windows 服务，核心代理进程，监听 `127.0.0.1:1088`（HTTP 代理）
- **Day8.exe**: GUI 托盘程序，负责登录和服务器选择
- **WSL 连通性**: WSL2 的 loopback 与 Windows 隔离，需通过 WSL 网关 IP 访问代理

## 关键细节

- 端口 1088 是 **HTTP 代理**，不是 SOCKS5
- Day8 **拒绝以管理员权限运行**，必须通过 `explorer.exe` 启动 GUI
- 自动启动通过 Windows 计划任务 `"Day8 VPN Auto-Start"` 实现（用户登录时触发）
- `launch_behavior` 必须设为 `"connect"` 才能自动连接
- Portproxy 必须在 Day8 连接成功 **之后** 再设置，否则会冲突

## 自动启动设置

```powershell
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
  -Argument '-NoProfile -WindowStyle Hidden -File "C:\Users\<user>\Desktop\day8_manager.ps1" start'
$trigger = New-ScheduledTaskTrigger -AtLogon
$principal = New-ScheduledTaskPrincipal -UserId '<user>' -LogonType Interactive
$settings = New-ScheduledTaskSettingsSet `
  -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
  -StartWhenAvailable -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 2)
Register-ScheduledTask -TaskName 'Day8 VPN Auto-Start' `
  -Action $action -Trigger $trigger -Principal $principal -Settings $settings
```
