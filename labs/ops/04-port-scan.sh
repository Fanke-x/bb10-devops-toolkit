#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

host="${1:-}"
ports="${2:-22,80,443,8080,3306,5432,6379,27017}"

if [ -z "$host" ]; then
  echo "usage: $0 <host> [ports]" >&2
  echo "example: $0 192.168.11.1 22,80,443" >&2
  exit 2
fi

echo "== port scan =="
echo "target: $host"
echo "ports: $ports"
echo

IFS=',' read -ra PORTS <<< "$ports"
for p in "${PORTS[@]}"; do
  if curl -sS --max-time 2 "http://${host}:${p}/" >/dev/null 2>&1; then
    echo "[$p] open (http)"
  elif echo | openssl s_client -connect "${host}:${p}" 2>/dev/null | grep -q "CONNECTED"; then
    echo "[$p] open (tls)"
  else
    echo "[$p] closed/filtered"
  fi
done
