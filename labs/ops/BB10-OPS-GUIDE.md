# BB10 (Term49) DevOps / 运维 / 网络安全 实践手册

> 适用于：BlackBerry 10 + Term49 + BerryCore 环境
> 
> **核心价值**：将 BlackBerry Q20 改造为便携式 DevOps 工具箱

---

## 零、BB10 能力总览

### 🎯 核心定位
你的 BB10 现在是一个功能完整的**移动 DevOps 工作站**，具备以下核心能力：

#### **便携性优势**
- 📱 **口袋工具箱**：真正的便携式 DevOps 环境
- 🔋 **长续航电池**：BlackBerry 企业级续航
- 📶 **多网络支持**：Wi-Fi、移动数据、USB 网络共享
- 🛡️ **企业级安全**：BlackBerry 安全架构

#### **DevOps 工具链**
- **网络运维**：SSH 管理、端口扫描、健康检查、日志分析
- **安全审计**：Wi-Fi 检查、漏洞扫描、信息收集
- **开发辅助**：API 测试、配置管理、代码部署、监控告警
- **数据管理**：密码存储、笔记收藏、文件同步

### 🛠️ 完整工具集

#### **基础运维**
| 工具 | 功能 | 适用场景 |
|------|------|----------|
| `07-health-check.sh` | 系统健康监控 | 服务器状态检查 |
| `04-port-scan.sh` | 端口安全扫描 | 网络安全评估 |
| `05-ssl-audit.sh` | HTTPS 证书审计 | Web 安全检查 |
| `06-http-headers.sh` | HTTP 安全头分析 | Web 应用安全 |

#### **信息收集 & 安全测试**
| 工具 | 功能 | 适用场景 |
|------|------|----------|
| `09-recon.sh` | 目标侦察 | 域名信息收集 |
| `10-dir-enum.sh` | 目录枚举 | 敏感文件发现 |
| `11-subdomain-check.sh` | 子域名探测 | 资产发现 |
| `12-vuln-check.sh` | 漏洞检查 | 基础安全评估 |
| `13-log-collector.sh` | 日志收集 | 系统日志分析 |
| `14-log-analyzer.sh` | 日志分析 | 异常检测 |
| `15-alert.sh` | 监控告警 | 事件通知 |
| `16-report.sh` | 安全报告 | 审计报告生成 |
| `17-wifi-audit.sh` | Wi-Fi 安全审计 | 无线网络评估 |

#### **开发与部署**
| 工具 | 功能 | 适用场景 |
|------|------|----------|
| `18-secrets.sh` | 密钥管理 | 密码和令牌存储 |
| `19-ssh-menu.sh` | SSH 连接管理 | 服务器连接菜单 |
| `20-web-monitor.sh` | Web 服务监控 | 网站可用性检查 |
| `21-api-tester.sh` | API 接口测试 | RESTful API 调试 |
| `22-speedtest.sh` | 网络速度测试 | 带宽性能评估 |
| `23-notes.sh` | 快速笔记 | 命令片段收藏 |
| `24-tunnel.sh` | SSH 隧道管理 | 端口转发代理 |

#### **高级 DevOps 工具**
| 工具 | 功能 | 状态 | 适用场景 |
|------|------|------|----------|
| `25-2fa-totp.sh` | 2FA TOTP 验证器 | ✅ 完成 | 时间令牌生成 |
| `26-container-mgmt.sh` | 容器管理 | ✅ 完成 | Docker/Podman 远程控制 |
| `27-cicd-monitor.sh` | CI/CD 监控 | ✅ 完成 | 构建状态跟踪 |
| `28-db-tools.sh` | 数据库工具 | ✅ 完成 | SQL 查询和备份 |
| `29-cloud-mgmt.sh` | 云服务管理 | ✅ 完成 | AWS/GCP/Azure CLI |
| `05-ssl-audit.sh` | HTTPS 证书审计 | Web 安全检查 |
| `06-http-headers.sh` | HTTP 安全头分析 | Web 应用安全 |

#### **信息收集 & 安全测试**
| 工具 | 功能 | 适用场景 |
|------|------|----------|
| `09-recon.sh` | 目标侦察 | 域名信息收集 |
| `10-dir-enum.sh` | 目录枚举 | 敏感文件发现 |
| `11-subdomain-check.sh` | 子域名探测 | 资产发现 |
| `12-vuln-check.sh` | 漏洞检查 | 基础安全评估 |

#### **监控 & 运维**
| 工具 | 功能 | 适用场景 |
|------|------|----------|
| `13-log-collector.sh` | 日志收集 | 远程日志获取 |
| `14-log-analyzer.sh` | 日志分析 | 威胁检测分析 |
| `15-alert.sh` | 告警系统 | 自动化监控 |
| `16-report.sh` | 巡检报告 | Markdown 报告生成 |

#### **实用工具**
| 工具 | 功能 | 适用场景 |
|------|------|----------|
| `17-wifi-audit.sh` | Wi-Fi 安全审计 | 网络安全评估 |
| `18-secrets.sh` | 密码管理器 | 敏感信息存储 |
| `19-ssh-menu.sh` | SSH 连接管理 | 快速主机连接 |
| `20-web-monitor.sh` | 网站变化监控 | 内容监控 |
| `21-api-tester.sh` | API 接口测试 | REST API 调试 |
| `22-speedtest.sh` | 网络测速 | 性能测试 |
| `23-notes.sh` | 快速笔记 | 命令片段收藏 |
| `24-tunnel.sh` | SSH 隧道管理 | 端口转发代理 |

### 🌟 实际应用场景

#### **家庭网络管理**
```bash
# 路由器和 NAS 管理
ssh bb10 '~/labs/ops/19-ssh-menu.sh add router 192.168.1.1 22 admin'
ssh bb10 '~/labs/ops/19-ssh-menu.sh connect router'

# 网络安全检查
ssh bb10 '~/labs/ops/17-wifi-audit.sh'
ssh bb10 '~/labs/ops/04-port-scan.sh 192.168.1.1'
```

#### **企业 DevOps**
```bash
# 服务器监控和告警
ssh bb10 '~/labs/ops/15-alert.sh'
ssh bb10 '~/labs/ops/07-health-check.sh'

# 日志分析和报告
ssh bb10 '~/labs/ops/14-log-analyzer.sh /var/log/auth.log'
ssh bb10 '~/labs/ops/16-report.sh'
```

#### **开发环境**
```bash
# API 测试和调试
ssh bb10 '~/labs/ops/21-api-tester.sh add get-user GET https://api.example.com/users/1'
ssh bb10 '~/labs/ops/21-api-tester.sh run get-user'

# 配置和密码管理
ssh bb10 '~/labs/ops/18-secrets.sh add github-token ghp_123456...'
ssh bb10 '~/labs/ops/23-notes.sh add deploy "kubectl apply -f deployment.yaml"'
```

### 🚀 扩展可能性

#### **可进一步开发**
- **2FA 验证器**：TOTP 令牌生成器
- **VPN 管理器**：OpenVPN/WireGuard 配置工具
- **容器管理**：Docker/Podman 控制面板
- **CI/CD 监控**：构建状态和部署跟踪
- **云服务 CLI**：AWS/GCP/Azure 管理工具
- **物联网工具**：蓝牙/NFC 设备连接

#### **硬件增强**
- **USB 扩展**：外接键盘、网卡、存储设备
- **串口调试**：路由器/交换机控制台访问
- **移动网络**：4G/5G 数据连接
- **NFC 功能**：安全认证和设备配对

---

## 一、环境概览
# BB10 自动启动服务
# 循环重启 sshd（完全隐藏，无进程显示）
exec >/dev/null 2>&1
(
  while true; do
    /accounts/1000/shared/misc/berrycore/bin/sshd -D
    sleep 1
  done
) </dev/null >/dev/null 2>&1 &
disown

# 备选方案（如果上面不工作）
# nohup sh -c 'while true; do /accounts/1000/shared/misc/berrycore/bin/sshd -D; sleep 1; done' >/dev/null 2>&1 &

# 其他自动启动的服务可以在这里添加
# 例如：定时健康检查
# ( nohup sh -c 'while true; do ~/labs/ops/07-health-check.sh >> ~/logs/health.log 2>&1; sleep 300; done' & )<>/dev/null 2>&1
```全检测终端

---

## 一、环境概览

| 项目 | 说明 |
|------|------|
| 系统 | QNX (BlackBerry 10) |
| 用户 | Term49 沙箱用户（非 root） |
| 工具目录 | `/accounts/1000/shared/misc/berrycore/bin` |
| 数据目录 | `$HOME`（可写） |
| 网络 | Wi-Fi / USB 共享 |

### 可用工具（已确认）
```
bash, curl, jq, wget, openssl, ssh, scp, rsync, git, sqlite3, python3, nmap (受限), netstat
```

### 限制
- 无 root / sudo
- `ping` 可能 Permission denied
- 某些路径不可执行（需复制到 `$HOME`）
- tmux 需要特殊配置（socket 路径 + locale）

### BB10 兼容性说明
所有脚本已针对 BB10 环境优化：

1. **PATH 设置**：所有脚本开头添加 `export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"`
2. **命令兼容**：替换 `head -n 5` 为 `sed -n '1,5p'`（BB10 head 不支持 -n 参数）
3. **网络限制**：简化网络测试，避免 ping 等受限命令
4. **SQLite 语法**：使用 `CURRENT_TIMESTAMP` 而非 `datetime("now")`
5. **Shebang**：使用完整路径 `#!/accounts/1000/shared/misc/berrycore/bin/bash`

---

## 二、DevOps 场景

### 2.1 SSH 跳板 / 堡垒机
你的 BB10 可以作为"随身 SSH 客户端"连接远程服务器。

```sh
# 连接远程服务器
ssh -i ~/.ssh/id_rsa user@remote-server.com

# 通过跳板连接内网机器
ssh -J user@jump-host user@internal-host

# 端口转发（本地转发）：把远程 3306 映射到本地 3306
ssh -L 3306:localhost:3306 user@db-server
```

### 2.2 文件同步 / 备份
```sh
# rsync 同步目录到远端（需要 BB10 sshd 运行中）
# 注意：BB10 Term49 的 sshd 需要旧算法，建议用 ~/.ssh/config 配置别名
rsync -avz -e 'ssh' ~/data/ bb10:~/backup/

# scp 单文件传输
scp -O ~/file.txt bb10:~/path/

# 从远程拉取
scp -O bb10:~/path/file.txt ~/local/
```

### 2.3 Git 操作
```sh
# 克隆仓库
git clone https://github.com/user/repo.git

# 拉取 / 推送
cd repo && git pull && git push

# 查看状态 / 日志
git status
git log --oneline -10
```

### 2.4 定时任务模拟（无 cron）
在 `.profile` 里启动一个后台循环脚本：

```sh
# 每 5 分钟执行一次健康检查
nohup sh -c 'while true; do ~/labs/ops/07-health-check.sh >> ~/logs/health.log 2>&1; sleep 300; done' &

# 启动 sshd 服务（最稳定方式）
( nohup /accounts/1000/shared/misc/berrycore/bin/sshd -Dd >/dev/null 2>&1 & )<>/dev/null 2>&1
```ssh bb10 '~/labs/ops/22-speedtest.sh'

### 2.5 自动启动服务（.profile 配置）
在 BB10 Term49 的 `~/.profile` 中添加以下内容，开机自动启动 sshd：

```sh
# BB10 自动启动服务
# 方案1：用 tmux 持久化 sshd 会话（推荐）
if ! tmux has-session -t sshd 2>/dev/null; then
  tmux new-session -d -s sshd '/accounts/1000/shared/misc/berrycore/bin/sshd -Dd'
fi

# 方案2：循环重启 sshd（备选）
# while true; do
#   /accounts/1000/shared/misc/berrycore/bin/sshd -Dd
#   sleep 1  # 避免快速重启
# done &

# 其他自动启动的服务可以在这里添加
# 例如：定时健康检查
# ( nohup sh -c 'while true; do ~/labs/ops/07-health-check.sh >> ~/logs/health.log 2>&1; sleep 300; done' & )<>/dev/null 2>&1
```

---

## 三、运维场景

### 3.1 网络诊断
```sh
# 查看本机监听端口
netstat -an | grep LISTEN

# 查看所有连接
netstat -an | head -50

# 测试远程端口（用 curl / openssl）
curl -sS --max-time 3 http://host:port/ || echo "port closed"
echo | openssl s_client -connect host:443 -servername host 2>/dev/null | head -5

# DNS 查询（如果有 nslookup/dig）
nslookup example.com 8.8.8.8
```

### 3.2 TLS/证书检查
```sh
# 查看证书信息
echo | openssl s_client -connect example.com:443 -servername example.com 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -fingerprint -sha256

# 检查证书链
echo | openssl s_client -connect example.com:443 -showcerts 2>/dev/null
```

### 3.3 HTTP API 调试
```sh
# GET 请求
curl -sS https://httpbin.org/get | jq .

# POST JSON
curl -sS -X POST https://httpbin.org/post \
  -H "Content-Type: application/json" \
  -d '{"key":"value"}' | jq .

# 查看响应头
curl -sI https://example.com

# 带认证
curl -sS -u user:pass https://api.example.com/endpoint
```

### 3.4 日志分析
```sh
# 统计错误行
grep -c "ERROR" ~/logs/app.log

# 提取最近 50 行
tail -n 50 ~/logs/app.log

# 按关键字过滤
grep "timeout" ~/logs/app.log | tail -20

# 统计 IP 出现次数（假设日志格式有 IP）
awk '{print $1}' ~/logs/access.log | sort | uniq -c | sort -rn | head -10
```

### 3.5 SQLite 运维数据仓库
```sh
# 创建运维事件表
sqlite3 ~/db/ops.sqlite '
CREATE TABLE IF NOT EXISTS events(
  id INTEGER PRIMARY KEY,
  host TEXT,
  event TEXT,
  status TEXT,
  ts TEXT DEFAULT (datetime("now"))
);
'

# 插入事件
sqlite3 ~/db/ops.sqlite "INSERT INTO events(host, event, status) VALUES('server1', 'deploy', 'success');"

# 查询最近事件
sqlite3 ~/db/ops.sqlite "SELECT * FROM events ORDER BY id DESC LIMIT 10;"
```

---

## 四、网络安全场景

### 4.1 端口扫描（受限）
Term49 里 nmap 可能受限，但可以用 shell 循环 + curl/openssl 做基础扫描：

```sh
# 简易 TCP 端口探测
for port in 22 80 443 8080 3306; do
  (echo >/dev/tcp/192.168.11.1/$port) 2>/dev/null && echo "$port open" || echo "$port closed"
done

# 如果 /dev/tcp 不可用，用 curl
for port in 22 80 443 8080; do
  curl -sS --max-time 2 "http://192.168.11.1:$port/" >/dev/null 2>&1 && echo "$port open" || echo "$port closed"
done
```

### 4.2 SSL/TLS 安全检查
```sh
# 检查支持的协议
for proto in ssl3 tls1 tls1_1 tls1_2 tls1_3; do
  echo | openssl s_client -connect example.com:443 -$proto 2>/dev/null | grep -q "Cipher" && echo "$proto: supported" || echo "$proto: not supported"
done

# 检查弱密码套件
echo | openssl s_client -connect example.com:443 -cipher 'RC4' 2>&1 | grep -q "handshake" && echo "RC4: WEAK" || echo "RC4: disabled"
```

### 4.3 HTTP 安全头检查
```sh
curl -sI https://example.com | grep -iE "^(Strict-Transport|Content-Security|X-Frame|X-Content-Type|X-XSS)"
```

### 4.4 DNS 信息收集
```sh
# 查询 A 记录
nslookup example.com

# 查询 MX 记录（如果 dig 可用）
dig MX example.com +short

# 反向 DNS
nslookup 8.8.8.8
```

### 4.5 密码/哈希工具
```sh
# 生成随机密码
openssl rand -base64 16

# 计算文件 hash
openssl sha256 file.txt
openssl md5 file.txt

# 生成密钥对
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_new -N ""
```

### 4.6 本地蜜罐 / 监听
```sh
# 用 python 起一个简易 HTTP 蜜罐，记录访问
python3 -m http.server 8080 --bind 0.0.0.0

# 另一个窗口查看连接
netstat -an | grep 8080
```

---

## 五、脚本清单

### 基础运维
| 脚本 | 用途 |
|------|------|
| `04-port-scan.sh` | 简易端口扫描 |
| `05-ssl-audit.sh` | SSL 协议/套件审计 |
| `06-http-headers.sh` | HTTP 安全头检查 |
| `07-health-check.sh` | 服务健康检查 |
| `08-ops-log.sh` | 事件写入 SQLite |

### 渗透测试 / 信息收集
| 脚本 | 用途 |
|------|------|
| `09-recon.sh` | 目标域名侦察（DNS/证书/端口/robots） |
| `10-dir-enum.sh` | 目录枚举（敏感文件检测） |
| `11-subdomain-check.sh` | 子域名探测 |
| `12-vuln-check.sh` | 基础漏洞/配置检查 |

### 日志 / 告警 / 报告
| 脚本 | 用途 |
|------|------|
| `13-log-collector.sh` | 从远程服务器拉取日志 |
| `14-log-analyzer.sh` | 日志分析（IP/URL/状态码/攻击特征） |
| `15-alert.sh` | 告警系统（健康/端口/磁盘检查） |
| `16-report.sh` | 自动化巡检报告生成（Markdown） |

### 实用工具
| 脚本 | 用途 |
|------|------|
| `17-wifi-audit.sh` | Wi-Fi 安全审计（网关/DNS/Captive Portal/HTTPS 中间人检测） |
| `18-secrets.sh` | 密码/密钥管理器（本地 SQLite 存储） |
| `19-ssh-menu.sh` | SSH 快速连接菜单（保存常用主机） |
| `20-web-monitor.sh` | 网站变化监控（价格/状态页/公告） |
| `21-api-tester.sh` | API 接口测试工具（保存 + 重放请求） |
| `22-speedtest.sh` | 网络速度测试 |
| `23-notes.sh` | 快速笔记 / 命令片段收藏 |
| `24-tunnel.sh` | SSH 隧道管理（端口转发工具） |

---

## 六、快速部署

在 Mac 上同步到黑莓（假设已配置 `~/.ssh/config` 里的 `bb10` 别名）：
```sh
# rsync 同步脚本
rsync -avz ./labs/ops/ bb10:~/labs/ops/

# 或用 scp
scp -O ./labs/ops/*.sh bb10:~/labs/ops/

# 设置执行权限
ssh bb10 'chmod +x ~/labs/ops/*.sh'
```

---

## 七、使用示例

### 基础运维
```sh
# 端口扫描
./04-port-scan.sh 192.168.11.1 22,80,443

# SSL 审计
./05-ssl-audit.sh example.com 443

# HTTP 安全头
./06-http-headers.sh https://example.com

# 健康检查
./07-health-check.sh

# 记录事件
./08-ops-log.sh add server1 deploy success
./08-ops-log.sh list 10
./08-ops-log.sh search deploy
```

### 渗透测试 / 信息收集
```sh
# 目标侦察（生成报告到 ~/labs/out/recon/）
./09-recon.sh example.com

# 目录枚举（检测敏感文件）
./10-dir-enum.sh https://example.com

# 子域名探测
./11-subdomain-check.sh example.com

# 漏洞/配置检查
./12-vuln-check.sh https://example.com
```

### 日志 / 告警 / 报告
```sh
# 从远程拉取日志
./13-log-collector.sh user@server /var/log/nginx/access.log

# 分析日志
./14-log-analyzer.sh ~/logs/collected/server_xxx/access.log

# 告警
./15-alert.sh send error myapp "Service down"
./15-alert.sh check-health https://example.com
./15-alert.sh check-port 192.168.11.1 22
./15-alert.sh check-disk 80
./15-alert.sh list 20

# 生成巡检报告（Markdown）
./16-report.sh
```

### 实用工具
```sh
# Wi-Fi 安全审计（连上新网络后跑一下）
./17-wifi-audit.sh

# 密码/密钥管理
./18-secrets.sh add github-token "ghp_xxxx" apikey
./18-secrets.sh get github-token
./18-secrets.sh list

# SSH 快速连接菜单
./19-ssh-menu.sh add prod example.com 22 root ~/.ssh/id_rsa "生产服务器"
./19-ssh-menu.sh                # 显示菜单选择连接

# 网站变化监控
./20-web-monitor.sh add hacker-news https://news.ycombinator.com
./20-web-monitor.sh check
./20-web-monitor.sh history hacker-news

# API 测试
./21-api-tester.sh add get-ip GET https://api.ipify.org
./21-api-tester.sh run get-ip
./21-api-tester.sh history

# 网速测试
./22-speedtest.sh

# 快速笔记
./23-notes.sh quick "记得更新证书"
echo "curl -X POST ..." | ./23-notes.sh add "API 示例" "curl,api"
./23-notes.sh list
./23-notes.sh search curl

# SSH 隧道管理
./24-tunnel.sh add db-tunnel L db.example.com 3306 3306 user ~/.ssh/id_rsa
./24-tunnel.sh add proxy-tunnel D proxy.example.com 22 1080 user
./24-tunnel.sh list
./24-tunnel.sh start db-tunnel
./24-tunnel.sh status db-tunnel
./24-tunnel.sh stop db-tunnel

# 2FA TOTP 验证器
./25-2fa-totp.sh add github JBSWY3DPEHPK3PXP
./25-2fa-totp.sh uri myaccount otpauth://totp/MyAccount?secret=JBSWY3DPEHPK3PXP&issuer=Example
./25-2fa-totp.sh list
./25-2fa-totp.sh generate github
./25-2fa-totp.sh generate-all

# 容器管理
./26-container-mgmt.sh add-host docker-prod 192.168.1.100 22 root ~/.ssh/id_rsa
./26-container-mgmt.sh ps docker-prod
./26-container-mgmt.sh logs docker-prod myapp
./26-container-mgmt.sh exec docker-prod myapp 'ps aux'

# CI/CD 监控
./27-cicd-monitor.sh add-github myproject myorg myrepo ghp_123456...
./27-cicd-monitor.sh add-jenkins myci https://ci.example.com admin token123
./27-cicd-monitor.sh status-all
./27-cicd-monitor.sh builds myproject

# 数据库工具
./28-db-tools.sh add mydb mysql 192.168.1.100 3306 myapp root mypass
./28-db-tools.sh query mydb 'SELECT * FROM users LIMIT 5;'
./28-db-tools.sh tables mydb
./28-db-tools.sh backup mydb users

# 云服务管理
./29-cloud-mgmt.sh add-aws myaws us-east-1 AKIA... secret...
./29-cloud-mgmt.sh add-gcp mygcp my-project-123 key.json
./29-cloud-mgmt.sh status myaws
./29-cloud-mgmt.sh instances myaws
./29-cloud-mgmt.sh storage myaws
```

---

## 八、注意事项
- 仅在你拥有或授权的网络/设备上进行扫描/测试
- Term49 沙箱权限有限，部分命令可能失败
- curl HTTPS 可能需要 `-k`（跳过证书验证）或配置 `CURL_CA_BUNDLE`
- 建议把敏感数据（密钥、密码）放在 `~/.ssh/` 或 `~/.secrets/`，权限设 600
