#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# 服务器 SSH 快速连接菜单
# 用途：从 SQLite 读取主机列表，选择后自动 SSH 连接

DB="${HOME}/db/hosts.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-menu}"

usage() {
  echo "usage:"
  echo "  $0                        # 显示菜单并连接"
  echo "  $0 add <alias> <host> <port> <user> [key] [desc]"
  echo "  $0 list"
  echo "  $0 delete <alias>"
  echo "  $0 connect <alias>"
  exit 2
}

# 初始化
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS hosts(
  id INTEGER PRIMARY KEY,
  alias TEXT UNIQUE NOT NULL,
  host TEXT NOT NULL,
  port INTEGER DEFAULT 22,
  user TEXT NOT NULL,
  keyfile TEXT DEFAULT "",
  description TEXT DEFAULT "",
  last_used TEXT
);
'

do_connect() {
  alias="$1"
  row=$(sqlite3 "$DB" "SELECT host, port, user, keyfile FROM hosts WHERE alias='$alias' LIMIT 1;")
  if [ -z "$row" ]; then
    echo "Host not found: $alias"
    exit 1
  fi
  
  host=$(echo "$row" | cut -d'|' -f1)
  port=$(echo "$row" | cut -d'|' -f2)
  user=$(echo "$row" | cut -d'|' -f3)
  keyfile=$(echo "$row" | cut -d'|' -f4)
  
  # 更新 last_used
  sqlite3 "$DB" "UPDATE hosts SET last_used=CURRENT_TIMESTAMP WHERE alias='$alias';" 2>/dev/null || true
  
  echo "Connecting to $user@$host:$port ..."
  if [ -n "$keyfile" ] && [ -f "$keyfile" ]; then
    exec ssh -i "$keyfile" -p "$port" "$user@$host"
  else
    exec ssh -p "$port" "$user@$host"
  fi
}

case "$action" in
  add)
    alias="${2:-}"
    host="${3:-}"
    port="${4:-22}"
    user="${5:-}"
    keyfile="${6:-}"
    desc="${7:-}"
    
    [ -z "$alias" ] || [ -z "$host" ] || [ -z "$user" ] && usage
    
    sqlite3 "$DB" "INSERT OR REPLACE INTO hosts(alias, host, port, user, keyfile, description) VALUES('$alias', '$host', '$port', '$user', '$keyfile', '$desc');"
    echo "Added: $alias -> $user@$host:$port"
    ;;
    
  list)
    sqlite3 -header -column "$DB" "SELECT alias, user, host, port, description, last_used FROM hosts ORDER BY alias;"
    ;;
    
  delete)
    alias="${2:-}"
    [ -z "$alias" ] && usage
    sqlite3 "$DB" "DELETE FROM hosts WHERE alias='$alias';"
    echo "Deleted: $alias"
    ;;
    
  connect)
    alias="${2:-}"
    [ -z "$alias" ] && usage
    do_connect "$alias"
    ;;
    
  menu|"")
    echo "== SSH Quick Connect =="
    echo
    
    # 列出所有主机
    hosts=$(sqlite3 "$DB" "SELECT alias FROM hosts ORDER BY alias;")
    if [ -z "$hosts" ]; then
      echo "No hosts configured. Add one first:"
      echo "  $0 add myserver example.com 22 root ~/.ssh/id_rsa 'My Server'"
      exit 0
    fi
    
    i=1
    declare -A menu
    while IFS= read -r alias; do
      row=$(sqlite3 "$DB" "SELECT user, host, port, description FROM hosts WHERE alias='$alias' LIMIT 1;")
      user=$(echo "$row" | cut -d'|' -f1)
      host=$(echo "$row" | cut -d'|' -f2)
      port=$(echo "$row" | cut -d'|' -f3)
      desc=$(echo "$row" | cut -d'|' -f4)
      
      echo "  $i) $alias - $user@$host:$port ${desc:+($desc)}"
      menu[$i]="$alias"
      i=$((i + 1))
    done <<< "$hosts"
    
    echo "  0) Exit"
    echo
    echo -n "Select: "
    read -r choice
    
    if [ "$choice" = "0" ] || [ -z "$choice" ]; then
      echo "Bye"
      exit 0
    fi
    
    selected="${menu[$choice]:-}"
    if [ -n "$selected" ]; then
      do_connect "$selected"
    else
      echo "Invalid choice"
      exit 1
    fi
    ;;
    
  *)
    usage
    ;;
esac
