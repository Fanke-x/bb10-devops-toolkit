#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 基础漏洞/配置检查脚本
# 用途：检测常见安全配置问题

export OPENSSL_CONF=/dev/null

url="${1:-}"

if [ -z "$url" ]; then
  echo "usage: $0 <url>" >&2
  echo "example: $0 https://example.com" >&2
  exit 2
fi

# 解析 host
host=$(echo "$url" | sed -E 's|https?://||' | sed 's|/.*||')

echo "== Vulnerability / Config Check =="
echo "target: $url"
echo "host: $host"
echo "time: $(date)"
echo

echo "== 1. HTTP Security Headers =="
headers=$(curl -k -sI "$url" 2>/dev/null)

check_header() {
  name="$1"
  if echo "$headers" | grep -qi "^${name}:"; then
    echo "[OK]      $name"
  else
    echo "[MISSING] $name"
  fi
}

check_header "Strict-Transport-Security"
check_header "Content-Security-Policy"
check_header "X-Frame-Options"
check_header "X-Content-Type-Options"
check_header "X-XSS-Protection"
check_header "Referrer-Policy"
echo

echo "== 2. Server Information Disclosure =="
server=$(echo "$headers" | grep -i "^Server:" | head -1)
if [ -n "$server" ]; then
  echo "[INFO] $server"
else
  echo "[OK] Server header not disclosed"
fi

powered=$(echo "$headers" | grep -i "^X-Powered-By:" | head -1)
if [ -n "$powered" ]; then
  echo "[INFO] $powered"
else
  echo "[OK] X-Powered-By not disclosed"
fi
echo

echo "== 3. SSL/TLS Configuration =="
echo "-- Protocol Support --"
for proto in ssl3 tls1 tls1_1 tls1_2 tls1_3; do
  flag="-${proto//_/.}"
  if echo | openssl s_client -connect "${host}:443" "$flag" 2>/dev/null | grep -q "Cipher"; then
    if [ "$proto" = "ssl3" ] || [ "$proto" = "tls1" ] || [ "$proto" = "tls1_1" ]; then
      echo "[WEAK]    $proto supported (should be disabled)"
    else
      echo "[OK]      $proto supported"
    fi
  else
    echo "[--]      $proto not supported"
  fi
done
echo

echo "-- Weak Ciphers --"
for cipher in RC4 DES 3DES NULL EXPORT; do
  if echo | openssl s_client -connect "${host}:443" -cipher "$cipher" 2>&1 | grep -qi "handshake\|connected"; then
    echo "[WEAK]    $cipher enabled"
  else
    echo "[OK]      $cipher disabled"
  fi
done
echo

echo "== 4. Cookie Security =="
cookies=$(echo "$headers" | grep -i "^Set-Cookie:")
if [ -n "$cookies" ]; then
  echo "$cookies" | while read -r line; do
    echo "Cookie: $line"
    if echo "$line" | grep -qi "Secure"; then
      echo "  [OK] Secure flag"
    else
      echo "  [MISSING] Secure flag"
    fi
    if echo "$line" | grep -qi "HttpOnly"; then
      echo "  [OK] HttpOnly flag"
    else
      echo "  [MISSING] HttpOnly flag"
    fi
    if echo "$line" | grep -qi "SameSite"; then
      echo "  [OK] SameSite flag"
    else
      echo "  [MISSING] SameSite flag"
    fi
  done
else
  echo "[--] No cookies set"
fi
echo

echo "== 5. CORS Configuration =="
cors=$(curl -k -sI -H "Origin: https://evil.com" "$url" 2>/dev/null | grep -i "Access-Control-Allow-Origin")
if [ -n "$cors" ]; then
  if echo "$cors" | grep -q "\*"; then
    echo "[WARN] CORS allows all origins: $cors"
  elif echo "$cors" | grep -qi "evil.com"; then
    echo "[WARN] CORS reflects arbitrary origin: $cors"
  else
    echo "[INFO] $cors"
  fi
else
  echo "[OK] No permissive CORS headers"
fi
echo

echo "== 6. Sensitive Files =="
sensitive=(
  ".git/config"
  ".env"
  "wp-config.php"
  "config.php"
  ".htaccess"
  "backup.zip"
  "phpinfo.php"
)
for path in "${sensitive[@]}"; do
  code=$(curl -k -sS -o /dev/null -w "%{http_code}" --max-time 3 "${url%/}/${path}" 2>/dev/null || echo "000")
  if [ "$code" = "200" ]; then
    echo "[FOUND] $path (200)"
  else
    echo "[--]    $path ($code)"
  fi
done
