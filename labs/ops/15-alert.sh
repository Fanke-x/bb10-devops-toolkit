#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 告警脚本
# 用途：检测条件触发时发送告警（写入本地 + 可选 webhook）

# 配置
ALERT_LOG="${HOME}/logs/alerts.log"
ALERT_DB="${HOME}/db/alerts.sqlite"
# WEBHOOK_URL=""  # 可选：设置 webhook URL

mkdir -p "$(dirname "$ALERT_LOG")"
mkdir -p "$(dirname "$ALERT_DB")"

action="${1:-}"

usage() {
  echo "usage:"
  echo "  $0 send <level> <source> <message>"
  echo "  $0 list [limit]"
  echo "  $0 check-health <url>"
  echo "  $0 check-port <host> <port>"
  echo "  $0 check-disk [threshold%]"
  echo
  echo "levels: info, warn, error, critical"
  exit 2
}

# 初始化数据库
sqlite3 "$ALERT_DB" '
CREATE TABLE IF NOT EXISTS alerts(
  id INTEGER PRIMARY KEY,
  ts TEXT DEFAULT (datetime("now")),
  level TEXT,
  source TEXT,
  message TEXT
);
'

send_alert() {
  level="$1"
  source="$2"
  message="$3"
  ts="$(date '+%Y-%m-%d %H:%M:%S')"
  
  # 写日志
  echo "[$ts] [$level] [$source] $message" >> "$ALERT_LOG"
  
  # 写数据库
  sqlite3 "$ALERT_DB" "INSERT INTO alerts(level, source, message) VALUES('$level', '$source', '$message');"
  
  # 可选：发送 webhook
  if [ -n "${WEBHOOK_URL:-}" ]; then
    curl -sS -X POST "$WEBHOOK_URL" \
      -H "Content-Type: application/json" \
      -d "{\"level\":\"$level\",\"source\":\"$source\",\"message\":\"$message\",\"time\":\"$ts\"}" \
      >/dev/null 2>&1 || true
  fi
  
  echo "ALERT [$level] $source: $message"
}

case "$action" in
  send)
    level="${2:-}"
    source="${3:-}"
    message="${4:-}"
    [ -z "$level" ] || [ -z "$source" ] || [ -z "$message" ] && usage
    send_alert "$level" "$source" "$message"
    ;;
    
  list)
    limit="${2:-20}"
    echo "== Recent Alerts =="
    sqlite3 -header -column "$ALERT_DB" "SELECT id, ts, level, source, message FROM alerts ORDER BY id DESC LIMIT $limit;"
    ;;
    
  check-health)
    url="${2:-}"
    [ -z "$url" ] && usage
    code=$(curl -k -sS -o /dev/null -w "%{http_code}" --max-time 10 "$url" 2>/dev/null || echo "000")
    if [ "$code" = "200" ] || [ "$code" = "301" ] || [ "$code" = "302" ]; then
      echo "[OK] $url ($code)"
    else
      send_alert "error" "health-check" "$url returned $code"
    fi
    ;;
    
  check-port)
    host="${2:-}"
    port="${3:-}"
    [ -z "$host" ] || [ -z "$port" ] && usage
    if curl -sS --max-time 3 "http://${host}:${port}/" >/dev/null 2>&1; then
      echo "[OK] ${host}:${port} open"
    elif echo | openssl s_client -connect "${host}:${port}" 2>/dev/null | grep -q "CONNECTED"; then
      echo "[OK] ${host}:${port} open (tls)"
    else
      send_alert "error" "port-check" "${host}:${port} is closed/unreachable"
    fi
    ;;
    
  check-disk)
    threshold="${2:-80}"
    # 简单检查 $HOME 所在分区
    usage_pct=$(df -h "$HOME" 2>/dev/null | tail -1 | awk '{print $5}' | tr -d '%' || echo "0")
    if [ "$usage_pct" -ge "$threshold" ]; then
      send_alert "warn" "disk-check" "Disk usage at ${usage_pct}% (threshold: ${threshold}%)"
    else
      echo "[OK] Disk usage: ${usage_pct}%"
    fi
    ;;
    
  *)
    usage
    ;;
esac
