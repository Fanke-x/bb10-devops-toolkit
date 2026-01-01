#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 信息收集 / 侦察脚本
# 用途：对目标域名进行基础信息收集

export OPENSSL_CONF=/dev/null

domain="${1:-}"

if [ -z "$domain" ]; then
  echo "usage: $0 <domain>" >&2
  echo "example: $0 example.com" >&2
  exit 2
fi

OUTDIR="${HOME}/labs/out/recon"
mkdir -p "$OUTDIR"
ts="$(date +%Y%m%d_%H%M%S)"
out="$OUTDIR/${domain}_${ts}.txt"

{
  echo "== Recon Report =="
  echo "target: $domain"
  echo "time: $(date)"
  echo

  echo "== DNS Records =="
  echo "-- A record --"
  nslookup "$domain" 2>/dev/null | grep -A5 "Name:" || echo "(nslookup failed)"
  echo

  echo "-- MX record --"
  nslookup -type=mx "$domain" 2>/dev/null | grep -i "mail" || echo "(no MX or failed)"
  echo

  echo "-- NS record --"
  nslookup -type=ns "$domain" 2>/dev/null | grep -i "nameserver" || echo "(no NS or failed)"
  echo

  echo "== HTTP Headers =="
  curl -k -sI "https://${domain}" 2>/dev/null | head -20 || echo "(curl failed)"
  echo

  echo "== TLS Certificate =="
  echo | openssl s_client -connect "${domain}:443" -servername "$domain" 2>/dev/null \
    | openssl x509 -noout -subject -issuer -dates -serial 2>/dev/null || echo "(openssl failed)"
  echo

  echo "== Common Ports =="
  for p in 21 22 25 80 443 3306 5432 8080 8443; do
    if curl -sS --max-time 2 "http://${domain}:${p}/" >/dev/null 2>&1; then
      echo "[$p] open (http)"
    elif echo | openssl s_client -connect "${domain}:${p}" 2>/dev/null | grep -q "CONNECTED"; then
      echo "[$p] open (tls)"
    else
      echo "[$p] closed/filtered"
    fi
  done
  echo

  echo "== Robots.txt =="
  curl -k -sS "https://${domain}/robots.txt" 2>/dev/null | head -30 || echo "(not found)"
  echo

  echo "== Security.txt =="
  curl -k -sS "https://${domain}/.well-known/security.txt" 2>/dev/null | head -20 || echo "(not found)"

} | tee "$out"

echo
echo "Saved: $out"
