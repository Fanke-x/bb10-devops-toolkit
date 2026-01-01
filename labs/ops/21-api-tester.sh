#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# API 接口测试工具
# 用途：保存常用 API 请求，快速重放测试

DB="${HOME}/db/api.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-}"

usage() {
  echo "usage:"
  echo "  $0 add <name> <method> <url> [headers] [body]"
  echo "  $0 run <name>"
  echo "  $0 list"
  echo "  $0 delete <name>"
  echo "  $0 history [name]"
  echo
  echo "example:"
  echo "  $0 add get-user GET https://api.example.com/user"
  echo "  $0 add create-user POST https://api.example.com/user 'Content-Type: application/json' '{\"name\":\"test\"}'"
  echo "  $0 run get-user"
  exit 2
}

# 初始化
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS requests(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  method TEXT NOT NULL,
  url TEXT NOT NULL,
  headers TEXT DEFAULT "",
  body TEXT DEFAULT "",
  created_at TEXT DEFAULT (datetime("now"))
);
CREATE TABLE IF NOT EXISTS history(
  id INTEGER PRIMARY KEY,
  request_name TEXT NOT NULL,
  status_code INTEGER,
  response_time REAL,
  response_size INTEGER,
  run_at TEXT DEFAULT (datetime("now"))
);
'

case "$action" in
  add)
    name="${2:-}"
    method="${3:-}"
    url="${4:-}"
    headers="${5:-}"
    body="${6:-}"
    
    [ -z "$name" ] || [ -z "$method" ] || [ -z "$url" ] && usage
    
    # 转义单引号
    headers_escaped=$(echo "$headers" | sed "s/'/''/g")
    body_escaped=$(echo "$body" | sed "s/'/''/g")
    
    sqlite3 "$DB" "INSERT OR REPLACE INTO requests(name, method, url, headers, body) VALUES('$name', '$method', '$url', '$headers_escaped', '$body_escaped');"
    echo "Added: $name [$method] $url"
    ;;
    
  list)
    sqlite3 -header -column "$DB" "SELECT name, method, url, created_at FROM requests ORDER BY name;"
    ;;
    
  delete)
    name="${2:-}"
    [ -z "$name" ] && usage
    sqlite3 "$DB" "DELETE FROM requests WHERE name='$name';"
    echo "Deleted: $name"
    ;;
    
  run)
    name="${2:-}"
    [ -z "$name" ] && usage
    
    row=$(sqlite3 "$DB" "SELECT method, url, headers, body FROM requests WHERE name='$name' LIMIT 1;")
    if [ -z "$row" ]; then
      echo "Request not found: $name"
      exit 1
    fi
    
    method=$(echo "$row" | cut -d'|' -f1)
    url=$(echo "$row" | cut -d'|' -f2)
    headers=$(echo "$row" | cut -d'|' -f3)
    body=$(echo "$row" | cut -d'|' -f4)
    
    echo "== API Test: $name =="
    echo "[$method] $url"
    echo
    
    # 构建 curl 命令
    cmd="curl -k -sS -w '\n---\nHTTP %{http_code} | Time: %{time_total}s | Size: %{size_download} bytes\n'"
    cmd="$cmd -X $method"
    
    if [ -n "$headers" ]; then
      # 支持多个 header（用 ; 分隔）
      IFS=';' read -ra HDRS <<< "$headers"
      for h in "${HDRS[@]}"; do
        h=$(echo "$h" | xargs)  # trim
        [ -n "$h" ] && cmd="$cmd -H '$h'"
      done
    fi
    
    if [ -n "$body" ]; then
      cmd="$cmd -d '$body'"
    fi
    
    cmd="$cmd '$url'"
    
    echo "Request:"
    [ -n "$headers" ] && echo "  Headers: $headers"
    [ -n "$body" ] && echo "  Body: $body"
    echo
    
    echo "Response:"
    start_time=$(date +%s.%N 2>/dev/null || date +%s)
    
    # 执行请求
    response=$(eval "$cmd" 2>&1)
    
    echo "$response" | /accounts/1000/shared/misc/berrycore/bin/jq . 2>/dev/null || echo "$response"
    
    # 记录历史
    status=$(echo "$response" | grep "HTTP " | awk '{print $2}' || echo "0")
    time_taken=$(echo "$response" | grep "Time:" | sed 's/.*Time: //' | sed 's/s.*//' || echo "0")
    size=$(echo "$response" | grep "Size:" | sed 's/.*Size: //' | sed 's/ bytes.*//' || echo "0")
    
    sqlite3 "$DB" "INSERT INTO history(request_name, status_code, response_time, response_size) VALUES('$name', ${status:-0}, ${time_taken:-0}, ${size:-0});" 2>/dev/null || true
    ;;
    
  history)
    name="${2:-}"
    if [ -n "$name" ]; then
      sqlite3 -header -column "$DB" "SELECT id, run_at, status_code, response_time, response_size FROM history WHERE request_name='$name' ORDER BY id DESC LIMIT 20;"
    else
      sqlite3 -header -column "$DB" "SELECT id, request_name, run_at, status_code, response_time FROM history ORDER BY id DESC LIMIT 30;"
    fi
    ;;
    
  *)
    usage
    ;;
esac
