#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 目录枚举脚本
# 用途：检测常见敏感路径是否暴露

url="${1:-}"

if [ -z "$url" ]; then
  echo "usage: $0 <base-url>" >&2
  echo "example: $0 https://example.com" >&2
  exit 2
fi

# 去掉末尾斜杠
url="${url%/}"

echo "== Directory Enumeration =="
echo "target: $url"
echo "time: $(date)"
echo

# 常见敏感路径
paths=(
  "robots.txt"
  ".git/config"
  ".git/HEAD"
  ".env"
  ".htaccess"
  "wp-config.php"
  "config.php"
  "config.yml"
  "config.json"
  ".well-known/security.txt"
  "admin"
  "admin/"
  "login"
  "login/"
  "api"
  "api/"
  "api/v1"
  "graphql"
  "swagger.json"
  "openapi.json"
  "backup.zip"
  "backup.sql"
  "dump.sql"
  "database.sql"
  ".DS_Store"
  "server-status"
  "phpinfo.php"
  "info.php"
  "test.php"
  ".svn/entries"
  "WEB-INF/web.xml"
)

found=0
for path in "${paths[@]}"; do
  full="${url}/${path}"
  code=$(curl -k -sS -o /dev/null -w "%{http_code}" --max-time 5 "$full" 2>/dev/null || echo "000")
  
  if [ "$code" = "200" ]; then
    echo "[FOUND]  $code $path"
    found=$((found + 1))
  elif [ "$code" = "301" ] || [ "$code" = "302" ] || [ "$code" = "307" ]; then
    echo "[REDIR]  $code $path"
  elif [ "$code" = "401" ] || [ "$code" = "403" ]; then
    echo "[AUTH]   $code $path"
  else
    echo "[--]     $code $path"
  fi
done

echo
echo "Found: $found accessible paths"
