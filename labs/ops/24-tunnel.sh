#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# SSH 隧道管理工具
# 用途：创建和管理 SSH 隧道（端口转发），适合数据库访问、内部服务代理等

DB="${HOME}/db/tunnels.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-list}"

usage() {
  echo "SSH Tunnel Manager for BB10"
  echo "usage:"
  echo "  $0 list                          # 列出所有隧道"
  echo "  $0 add <name> <type> <host> <port> <local_port> [user] [key]"
  echo "  $0 start <name>                  # 启动隧道"
  echo "  $0 stop <name>                   # 停止隧道"
  echo "  $0 status <name>                 # 查看隧道状态"
  echo "  $0 delete <name>                 # 删除隧道配置"
  echo ""
  echo "Tunnel types:"
  echo "  L    Local forwarding: 远程端口 -> 本地端口"
  echo "  R    Remote forwarding: 本地端口 -> 远程端口"
  echo "  D    Dynamic forwarding: SOCKS5 代理"
  echo ""
  echo "Examples:"
  echo "  $0 add db-tunnel L db.example.com 3306 3306 user ~/.ssh/id_rsa"
  echo "  $0 add proxy-tunnel D proxy.example.com 22 1080 user"
  exit 2
}

# 初始化数据库
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS tunnels(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  type TEXT NOT NULL,  -- L, R, D
  host TEXT NOT NULL,
  port INTEGER DEFAULT 22,
  local_port INTEGER NOT NULL,
  remote_port INTEGER,
  user TEXT DEFAULT "root",
  keyfile TEXT DEFAULT "",
  pid INTEGER DEFAULT 0,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  last_used TEXT
);
'

get_pid() {
  name="$1"
  sqlite3 "$DB" "SELECT pid FROM tunnels WHERE name='$name' AND pid > 0 LIMIT 1;" 2>/dev/null || echo ""
}

is_running() {
  pid="$1"
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
    return 0
  else
    return 1
  fi
}

stop_tunnel() {
  name="$1"
  pid=$(get_pid "$name")
  if [ -n "$pid" ] && is_running "$pid"; then
    echo "Stopping tunnel: $name (PID: $pid)"
    kill "$pid" 2>/dev/null || true
    sqlite3 "$DB" "UPDATE tunnels SET pid=0 WHERE name='$name';"
  else
    echo "Tunnel not running: $name"
  fi
}

start_tunnel() {
  name="$1"
  row=$(sqlite3 "$DB" "SELECT type, host, port, local_port, remote_port, user, keyfile FROM tunnels WHERE name='$name' LIMIT 1;")
  if [ -z "$row" ]; then
    echo "Tunnel not found: $name"
    exit 1
  fi

  type=$(echo "$row" | cut -d'|' -f1)
  host=$(echo "$row" | cut -d'|' -f2)
  port=$(echo "$row" | cut -d'|' -f3)
  local_port=$(echo "$row" | cut -d'|' -f4)
  remote_port=$(echo "$row" | cut -d'|' -f5)
  user=$(echo "$row" | cut -d'|' -f6)
  keyfile=$(echo "$row" | cut -d'|' -f7)

  # 检查是否已在运行
  pid=$(get_pid "$name")
  if [ -n "$pid" ] && is_running "$pid"; then
    echo "Tunnel already running: $name (PID: $pid)"
    exit 1
  fi

  echo "Starting tunnel: $name"

  # 构建 SSH 命令
  ssh_cmd="ssh"
  if [ -n "$keyfile" ]; then
    ssh_cmd="$ssh_cmd -i $keyfile"
  fi
  ssh_cmd="$ssh_cmd -N"  # No command execution

  case "$type" in
    L)
      # Local forwarding: -L local_port:host:remote_port
      if [ -z "$remote_port" ]; then
        remote_port="$local_port"
      fi
      ssh_cmd="$ssh_cmd -L $local_port:$host:$remote_port"
      ;;
    R)
      # Remote forwarding: -R remote_port:host:local_port
      if [ -z "$remote_port" ]; then
        remote_port="$local_port"
      fi
      ssh_cmd="$ssh_cmd -R $remote_port:$host:$local_port"
      ;;
    D)
      # Dynamic forwarding: -D local_port
      ssh_cmd="$ssh_cmd -D $local_port"
      ;;
    *)
      echo "Unknown tunnel type: $type"
      exit 1
      ;;
  esac

  ssh_cmd="$ssh_cmd -p $port ${user}@$host"

  echo "Command: $ssh_cmd"

  # 启动隧道（后台）
  nohup $ssh_cmd >/dev/null 2>&1 &
  pid=$!

  # 保存 PID
  sqlite3 "$DB" "UPDATE tunnels SET pid=$pid, last_used=CURRENT_TIMESTAMP WHERE name='$name';"

  echo "Tunnel started: $name (PID: $pid)"
  sleep 1

  # 检查是否成功启动
  if is_running "$pid"; then
    echo "✓ Tunnel is running"
  else
    echo "✗ Failed to start tunnel"
    sqlite3 "$DB" "UPDATE tunnels SET pid=0 WHERE name='$name';"
    exit 1
  fi
}

case "$action" in
  list)
    echo "SSH Tunnels:"
    echo "NAME              TYPE HOST:PORT          LOCAL    STATUS"
    echo "----------------------------------------------------------"
    sqlite3 "$DB" "SELECT name, type, host||':'||port, local_port, pid FROM tunnels ORDER BY name;" | while IFS='|' read -r name type host_port local_port pid; do
      if [ "$pid" -gt 0 ] && is_running "$pid"; then
        status="RUNNING"
      else
        status="STOPPED"
        if [ "$pid" -gt 0 ]; then
          # 清理无效 PID
          sqlite3 "$DB" "UPDATE tunnels SET pid=0 WHERE name='$name';"
        fi
      fi
      printf "%-17s %-4s %-18s %-8s %s\n" "$name" "$type" "$host_port" "$local_port" "$status"
    done
    ;;

  add)
    if [ $# -lt 6 ]; then
      usage
    fi
    name="$2"
    type="$3"
    host="$4"
    port="${5:-22}"
    local_port="$6"
    user="${7:-root}"
    keyfile="${8:-}"

    # 验证类型
    case "$type" in
      L|R|D) ;;
      *) echo "Invalid type: $type (must be L, R, or D)"; exit 1 ;;
    esac

    sqlite3 "$DB" "INSERT INTO tunnels (name, type, host, port, local_port, user, keyfile) VALUES ('$name', '$type', '$host', $port, $local_port, '$user', '$keyfile');"
    echo "Added tunnel: $name"
    ;;

  start)
    if [ $# -lt 2 ]; then
      usage
    fi
    start_tunnel "$2"
    ;;

  stop)
    if [ $# -lt 2 ]; then
      usage
    fi
    stop_tunnel "$2"
    ;;

  status)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    pid=$(get_pid "$name")
    if [ -n "$pid" ] && is_running "$pid"; then
      echo "Tunnel $name is RUNNING (PID: $pid)"
    else
      echo "Tunnel $name is STOPPED"
    fi
    ;;

  delete)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    stop_tunnel "$name"
    sqlite3 "$DB" "DELETE FROM tunnels WHERE name='$name';"
    echo "Deleted tunnel: $name"
    ;;

  *)
    usage
    ;;
esac
