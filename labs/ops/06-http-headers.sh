#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

url="${1:-}"

if [ -z "$url" ]; then
  echo "usage: $0 <url>" >&2
  echo "example: $0 https://example.com" >&2
  exit 2
fi

echo "== HTTP security headers =="
echo "url: $url"
echo

headers=$(curl -k -sI "$url")

check_header() {
  name="$1"
  if echo "$headers" | grep -qi "^${name}:"; then
    echo "[OK] $name"
    echo "$headers" | grep -i "^${name}:" | head -1
  else
    echo "[MISSING] $name"
  fi
  echo
}

check_header "Strict-Transport-Security"
check_header "Content-Security-Policy"
check_header "X-Frame-Options"
check_header "X-Content-Type-Options"
check_header "X-XSS-Protection"
check_header "Referrer-Policy"
check_header "Permissions-Policy"
