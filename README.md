# BB10 DevOps Toolkit 🛠️📱

<div align="center">

![BB10](https://img.shields.io/badge/BlackBerry-10-blue)
![Bash](https://img.shields.io/badge/Bash-5.0+-green)
![License](https://img.shields.io/badge/License-MIT-yellow)
![Platform](https://img.shields.io/badge/Platform-QNX-orange)

**Transform your BlackBerry Q20 into a complete mobile DevOps workstation**

[📖 Documentation](./labs/ops/BB10-OPS-GUIDE.md) •
[🚀 Quick Start](#-quick-start) •
[🛠️ Tools Overview](#-tools-overview)

</div>

---

## 🎯 What is BB10 DevOps Toolkit?

This project transforms the **BlackBerry Q20 (BB10)** into a **portable DevOps workstation** with 25+ professional tools for:

- **DevOps Operations**: Container management, CI/CD monitoring, database operations
- **Cloud Management**: AWS, GCP, Azure resource control
- **Security Auditing**: Network scanning, vulnerability assessment, Wi-Fi security
- **System Monitoring**: Health checks, log analysis, alerting systems
- **Development Tools**: 2FA authentication, API testing, SSH management

### 🌟 Key Features

- **📱 Pocket-sized**: True mobile DevOps environment
- **🔋 Long Battery Life**: BlackBerry enterprise-grade battery
- **📶 Multi-network**: Wi-Fi, mobile data, USB tethering
- **🛡️ Enterprise Security**: BlackBerry security architecture
- **⚡ Ready-to-use**: Pre-configured professional toolset

---

## 🛠️ Tools Overview

### Advanced DevOps Tools
| Tool | Function | Status |
|------|----------|--------|
| `25-2fa-totp.sh` | 2FA TOTP Authenticator | ✅ Complete |
| `26-container-mgmt.sh` | Container Management | ✅ Complete |
| `27-cicd-monitor.sh` | CI/CD Monitoring | ✅ Complete |
| `28-db-tools.sh` | Database Tools | ✅ Complete |
| `29-cloud-mgmt.sh` | Cloud Management | ✅ Complete |

### Core Operations Tools
| Category | Tools | Count |
|----------|-------|-------|
| **Network Security** | Port scan, SSL audit, HTTP headers | 3 tools |
| **Information Gathering** | Recon, subdomain check, directory enum | 3 tools |
| **Monitoring & Alerting** | Health check, log analysis, alerting | 4 tools |
| **Utilities** | SSH menu, API tester, speed test, notes | 6 tools |

---

## 🚀 Quick Start

### Prerequisites
- BlackBerry Q20 with Term49 + BerryCore
- SSH access to BB10 device
- Basic command line knowledge

### 1. Connect to BB10
```bash
# Connect via SSH (default port 2022)
ssh -p 2022 -o HostKeyAlgorithms=+ssh-rsa \
  -o PubkeyAcceptedKeyTypes=+ssh-rsa \
  blackberry@192.168.11.5
```

### 2. Run Health Check
```bash
cd ~/labs/ops
./07-health-check.sh
```

### 3. Add SSH Host
```bash
./19-ssh-menu.sh add router 192.168.1.1 22 admin
./19-ssh-menu.sh connect router
```

### 4. Security Audit
```bash
# Port scanning
./04-port-scan.sh example.com

# SSL certificate audit
./05-ssl-audit.sh example.com

# HTTP security headers
./06-http-headers.sh example.com
```

### 5. Advanced Operations

#### 2FA Token Generation
```bash
./25-2fa-totp.sh add github JBSWY3DPEHPK3PXP
./25-2fa-totp.sh generate github
```

#### Container Management
```bash
./26-container-mgmt.sh add-host prod 192.168.1.100 22 root ~/.ssh/id_rsa
./26-container-mgmt.sh ps prod
```

#### Database Operations
```bash
./28-db-tools.sh add mydb mysql 192.168.1.100 3306 myapp root mypass
./28-db-tools.sh query mydb "SELECT * FROM users LIMIT 5"
```

#### Cloud Management
```bash
./29-cloud-mgmt.sh add myaws aws us-east-1 AKIAIOSFODNN7EXAMPLE wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
./29-cloud-mgmt.sh instances myaws
```

---

## 📁 Project Structure

```
bb10-devops-toolkit/
├── labs/ops/                    # All operation tools
│   ├── 04-port-scan.sh         # Network port scanning
│   ├── 05-ssl-audit.sh         # SSL certificate audit
│   ├── 06-http-headers.sh      # HTTP security headers
│   ├── 07-health-check.sh      # System health monitoring
│   ├── 25-2fa-totp.sh          # 2FA TOTP authenticator
│   ├── 26-container-mgmt.sh    # Docker/Podman management
│   ├── 27-cicd-monitor.sh      # CI/CD pipeline monitoring
│   ├── 28-db-tools.sh          # Multi-database operations
│   ├── 29-cloud-mgmt.sh        # Cloud resource management
│   └── BB10-OPS-GUIDE.md       # Complete documentation
├── start-sshd.sh               # BB10 SSH server setup
├── README.md                   # This file
└── .gitignore                  # Git ignore rules
```

---

## 🔧 BB10 Compatibility

### Environment Requirements
- **OS**: QNX Neutrino (BlackBerry 10)
- **Shell**: Term49 + BerryCore bash
- **Tools**: curl, jq, sqlite3, openssl
- **Network**: SSH with legacy algorithms

### Key Optimizations
- **PATH Configuration**: Automatic BerryCore path setup
- **Legacy Algorithms**: SSH RSA key support
- **SQLite Storage**: Local configuration persistence
- **Error Handling**: Robust error recovery

---

## 📚 Documentation

- **[Complete Guide](./labs/ops/BB10-OPS-GUIDE.md)**: Detailed usage for all tools
- **[BB10 SSH Setup](./%23%20BB10%20(Term49)%20%E7%94%A8%E6%88%B7%E6%80%81%20sshd%20%E5%90%AF%E5%8A%A8%E8%84%9A%E6%9C%AC%E8%AF%B4%E6%98%8E.md)**: SSH server configuration

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## ⚠️ Disclaimer

This toolkit is designed for **ethical and legal use only**:
- Security testing requires explicit permission
- Respect applicable laws and regulations
- Use responsibly and professionally

---

<div align="center">

**Made with ❤️ for BlackBerry 10 enthusiasts**

[⭐ Star this repo](https://github.com/yourusername/bb10-devops-toolkit) if you find it useful!

</div>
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
