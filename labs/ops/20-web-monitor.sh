#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# 网站监控 + 变化检测
# 用途：定期检测网页内容变化（适合监控价格、状态页、公告等）

DB="${HOME}/db/monitor.sqlite"
CACHE_DIR="${HOME}/.cache/monitor"
mkdir -p "$(dirname "$DB")" "$CACHE_DIR"

action="${1:-}"

usage() {
  echo "usage:"
  echo "  $0 add <name> <url> [selector]     # 添加监控目标"
  echo "  $0 list                             # 列出所有目标"
  echo "  $0 check [name]                     # 检测变化"
  echo "  $0 delete <name>                    # 删除"
  echo "  $0 history <name>                   # 查看变化历史"
  echo
  echo "selector: 可选，用 grep 过滤特定内容（如 'price'）"
  exit 2
}

# 初始化
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS targets(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  url TEXT NOT NULL,
  selector TEXT DEFAULT "",
  last_hash TEXT DEFAULT "",
  last_check TEXT,
  created_at TEXT DEFAULT (datetime("now"))
);
CREATE TABLE IF NOT EXISTS changes(
  id INTEGER PRIMARY KEY,
  target_name TEXT NOT NULL,
  old_hash TEXT,
  new_hash TEXT,
  changed_at TEXT DEFAULT (datetime("now"))
);
'

get_content_hash() {
  url="$1"
  selector="${2:-}"
  
  content=$(curl -k -sS --max-time 30 "$url" 2>/dev/null || echo "")
  
  if [ -n "$selector" ]; then
    content=$(echo "$content" | grep -i "$selector" || echo "$content")
  fi
  
  # 移除空白、时间戳等噪音
  content=$(echo "$content" | tr -d '[:space:]' | sed 's/[0-9]\{10,\}//g')
  
  echo -n "$content" | openssl sha256 | awk '{print $2}'
}

case "$action" in
  add)
    name="${2:-}"
    url="${3:-}"
    selector="${4:-}"
    [ -z "$name" ] || [ -z "$url" ] && usage
    
    sqlite3 "$DB" "INSERT OR REPLACE INTO targets(name, url, selector) VALUES('$name', '$url', '$selector');"
    echo "Added: $name -> $url"
    ;;
    
  list)
    sqlite3 -header -column "$DB" "SELECT name, url, selector, last_check FROM targets ORDER BY name;"
    ;;
    
  delete)
    name="${2:-}"
    [ -z "$name" ] && usage
    sqlite3 "$DB" "DELETE FROM targets WHERE name='$name';"
    sqlite3 "$DB" "DELETE FROM changes WHERE target_name='$name';"
    echo "Deleted: $name"
    ;;
    
  check)
    filter_name="${2:-}"
    
    if [ -n "$filter_name" ]; then
      targets=$(sqlite3 "$DB" "SELECT name FROM targets WHERE name='$filter_name';")
    else
      targets=$(sqlite3 "$DB" "SELECT name FROM targets ORDER BY name;")
    fi
    
    if [ -z "$targets" ]; then
      echo "No targets to check"
      exit 0
    fi
    
    echo "== Website Monitor =="
    echo "time: $(date)"
    echo
    
    while IFS= read -r name; do
      row=$(sqlite3 "$DB" "SELECT url, selector, last_hash FROM targets WHERE name='$name' LIMIT 1;")
      url=$(echo "$row" | cut -d'|' -f1)
      selector=$(echo "$row" | cut -d'|' -f2)
      old_hash=$(echo "$row" | cut -d'|' -f3)
      
      echo -n "Checking $name ... "
      new_hash=$(get_content_hash "$url" "$selector")
      
      sqlite3 "$DB" "UPDATE targets SET last_check=datetime('now') WHERE name='$name';"
      
      if [ -z "$old_hash" ]; then
        echo "FIRST CHECK"
        sqlite3 "$DB" "UPDATE targets SET last_hash='$new_hash' WHERE name='$name';"
      elif [ "$old_hash" = "$new_hash" ]; then
        echo "NO CHANGE"
      else
        echo "CHANGED!"
        sqlite3 "$DB" "INSERT INTO changes(target_name, old_hash, new_hash) VALUES('$name', '$old_hash', '$new_hash');"
        sqlite3 "$DB" "UPDATE targets SET last_hash='$new_hash' WHERE name='$name';"
      fi
    done <<< "$targets"
    ;;
    
  history)
    name="${2:-}"
    [ -z "$name" ] && usage
    
    echo "== Change History: $name =="
    sqlite3 -header -column "$DB" "SELECT id, changed_at, old_hash, new_hash FROM changes WHERE target_name='$name' ORDER BY id DESC LIMIT 20;"
    ;;
    
  *)
    usage
    ;;
esac
