# BB10 (Term49) 用户态 sshd 启动脚本说明

## 背景 / 限制
- 你当前是 Term49 沙箱用户（非 root），不能做真正的“系统开机自启 service”。
- 但可以在用户目录启动一个 **用户态 sshd**，用于临时/备用端口提供 SSH。

> 你已经能通过 `192.168.11.5:2022` 连接，说明 2022 很可能已被现有 SSH 服务占用。
> 因此脚本默认使用 `2222`，避免冲突。

## 文件
- 脚本：`start-sshd.sh`
- 运行时目录（黑莓上）：`$HOME/.sshd/`
  - `sshd_config`
  - `ssh_host_rsa_key`
  - `sshd.pid`
  - `sshd.log`

## 部署到黑莓
在 Mac 上把脚本传到黑莓（示例）：

```sh
scp -P 2022 start-sshd.sh blackberry@192.168.11.5:bin/start-sshd.sh
ssh -p 2022 blackberry@192.168.11.5 'chmod +x ~/bin/start-sshd.sh'
```

> 说明：远端路径按你实际 `$HOME/bin` 调整。

## 使用方法（在黑莓上）
### 启动（默认 2222）
```sh
~/bin/start-sshd.sh
# 等同于：~/bin/start-sshd.sh 2222 start
```

### 指定端口启动（例如 2223）
```sh
~/bin/start-sshd.sh 2223 start
```

### 查看状态
```sh
~/bin/start-sshd.sh 2222 status
```

### 看日志
```sh
~/bin/start-sshd.sh 2222 logs
```

### 停止
```sh
~/bin/start-sshd.sh 2222 stop
```

## Mac 侧连接（示例：连接到脚本启动的 2222）
```sh
ssh -p 2222 \
  -i ~/.ssh/id_rsa_bb10 \
  -o HostKeyAlgorithms=+ssh-rsa \
  -o PubkeyAcceptedAlgorithms=+ssh-rsa \
  -o KexAlgorithms=+diffie-hellman-group1-sha1 \
  blackberry@192.168.11.5
```

## 常见问题排查
### 1) 端口冲突
现象：启动失败、日志里提示 bind/listen 失败。
处理：换端口，例如 `2222/2223/8022`。

### 2) 写入失败（error writing）
现象：脚本写 `~/.sshd/*` 失败。
处理：
- 确认 `$HOME` 目录可写
- 确认空间足够
- 看 `~/.sshd/sshd.log`

### 3) 外部连不上
现象：黑莓本地看似启动了，但 Mac 连接失败。
处理：
- 在黑莓上 `netstat -an | grep 2222`
- 确认有 `LISTEN`
- 确认 Wi‑Fi 同网段、无防火墙拦截s