# BB10 DevOps Toolkit

## 🎯 项目简介

将 BlackBerry Q20 (BB10) 改造为便携式 DevOps/运维/网络安全工具箱。

## 📱 核心特性

- **便携性**：口袋大小的 DevOps 工作站
- **完整工具链**：20+ 专业运维和安全工具
- **BB10 优化**：针对 BlackBerry 10 环境深度优化
- **即插即用**：开箱即用的专业工具集

## 🛠️ 工具概览

### 基础运维
- 健康检查、端口扫描、SSL 审计、HTTP 安全头分析

### 安全测试
- 信息收集、目录枚举、子域名探测、漏洞检查

### 监控告警
- 日志收集分析、告警系统、巡检报告生成

### 实用工具
- Wi-Fi 审计、密码管理、SSH 菜单、网站监控
- API 测试、网络测速、快速笔记、SSH 隧道
- **2FA 验证器**、**容器管理**、**CI/CD 监控**
- **数据库工具**、**云服务管理**

## 🚀 快速开始

### 1. 连接 BB10
```bash
ssh -oHostKeyAlgorithms=+ssh-rsa -oKexAlgorithms=+diffie-hellman-group1-sha1 -p 2022 mobile@192.168.11.5
```

### 2. 查看健康状态
```bash
~/labs/ops/07-health-check.sh
```

### 3. 添加 SSH 主机
```bash
~/labs/ops/19-ssh-menu.sh add router 192.168.1.1 22 admin
~/labs/ops/19-ssh-menu.sh connect router
```

### 4. 网络安全检查
```bash
~/labs/ops/17-wifi-audit.sh
~/labs/ops/04-port-scan.sh 192.168.1.1
```

### 5. 新功能示例

#### 2FA 验证器
```bash
~/labs/ops/25-2fa-totp.sh add github JBSWY3DPEHPK3PXP
~/labs/ops/25-2fa-totp.sh generate github
```

#### 容器管理
```bash
~/labs/ops/26-container-mgmt.sh add-host docker-prod 192.168.1.100 22 root
~/labs/ops/26-container-mgmt.sh ps docker-prod
```

#### CI/CD 监控
```bash
~/labs/ops/27-cicd-monitor.sh add-github myproject myorg myrepo ghp_123...
~/labs/ops/27-cicd-monitor.sh status myproject
```

#### 数据库工具
```bash
~/labs/ops/28-db-tools.sh add mydb mysql 192.168.1.100 3306 myapp root pass
~/labs/ops/28-db-tools.sh query mydb 'SELECT * FROM users LIMIT 5;'
```

#### 云服务管理
```bash
~/labs/ops/29-cloud-mgmt.sh add-aws myaws us-east-1 AKIA... secret...
~/labs/ops/29-cloud-mgmt.sh status myaws
```

## 📖 完整文档

详见 [`BB10-OPS-GUIDE.md`](labs/ops/BB10-OPS-GUIDE.md)

## 🔧 技术栈

- **平台**：BlackBerry 10 (QNX)
- **环境**：Term49 沙箱
- **工具链**：BerryCore (bash, curl, openssl, sqlite3, etc.)
- **脚本语言**：Bash + SQLite

## 🌟 应用场景

- **家庭网络管理**：路由器、NAS、智能家居运维
- **企业 DevOps**：服务器监控、日志分析、部署管理
- **网络安全审计**：Wi-Fi 安全、端口扫描、漏洞评估
- **开发辅助**：API 测试、配置管理、代码部署

## 📂 项目结构

```
bb10/
├── labs/ops/                 # 运维工具脚本
│   ├── 04-port-scan.sh      # 端口扫描
│   ├── 05-ssl-audit.sh      # SSL 审计
│   ├── 07-health-check.sh   # 健康检查
│   ├── 17-wifi-audit.sh     # Wi-Fi 审计
│   ├── 18-secrets.sh        # 密码管理
│   ├── 19-ssh-menu.sh       # SSH 菜单
│   └── BB10-OPS-GUIDE.md    # 完整使用指南
├── start-sshd.sh            # SSHD 启动脚本
└── Untitled-1.clj          # BB10 软件包列表
```

## 🤝 贡献

欢迎提交 Issue 和 Pull Request 来改进这个工具集！

## 📄 许可证

本项目仅供学习和个人使用，请遵守相关法律法规。</content>
<parameter name="filePath">/Users/a/Library/CloudStorage/OneDrive-个人/bb10/README.md
