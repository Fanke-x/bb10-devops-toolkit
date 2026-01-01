#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 子域名探测脚本
# 用途：检测常见子域名是否存在

domain="${1:-}"

if [ -z "$domain" ]; then
  echo "usage: $0 <domain>" >&2
  echo "example: $0 example.com" >&2
  exit 2
fi

echo "== Subdomain Check =="
echo "target: $domain"
echo "time: $(date)"
echo

# 常见子域名前缀
prefixes=(
  "www"
  "mail"
  "webmail"
  "smtp"
  "pop"
  "imap"
  "ftp"
  "api"
  "dev"
  "staging"
  "test"
  "beta"
  "admin"
  "portal"
  "app"
  "m"
  "mobile"
  "blog"
  "shop"
  "store"
  "cdn"
  "static"
  "assets"
  "img"
  "images"
  "media"
  "vpn"
  "remote"
  "git"
  "gitlab"
  "jenkins"
  "ci"
  "jira"
  "confluence"
  "wiki"
  "docs"
  "support"
  "help"
  "status"
  "monitor"
  "grafana"
  "kibana"
  "elastic"
  "db"
  "mysql"
  "postgres"
  "redis"
  "mongo"
  "ns1"
  "ns2"
  "dns"
)

found=0
for prefix in "${prefixes[@]}"; do
  subdomain="${prefix}.${domain}"
  
  # 用 nslookup 检测是否有 A 记录
  if nslookup "$subdomain" 2>/dev/null | grep -q "Address:"; then
    ip=$(nslookup "$subdomain" 2>/dev/null | grep "Address:" | tail -1 | awk '{print $2}')
    echo "[FOUND] $subdomain -> $ip"
    found=$((found + 1))
  else
    echo "[--]    $subdomain"
  fi
done

echo
echo "Found: $found subdomains"
