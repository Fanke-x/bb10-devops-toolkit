#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

export OPENSSL_CONF=/dev/null

host="${1:-}"
port="${2:-443}"

if [ -z "$host" ]; then
  echo "usage: $0 <host> [port]" >&2
  exit 2
fi

echo "== SSL/TLS audit =="
echo "target: ${host}:${port}"
echo

for proto in ssl3 tls1 tls1_1 tls1_2 tls1_3; do
  flag="-${proto//_/.}"
  if echo | openssl s_client -connect "${host}:${port}" "$flag" 2>/dev/null | grep -q "Cipher"; then
    echo "$proto: SUPPORTED"
  else
    echo "$proto: not supported"
  fi
done

echo
echo "-- weak ciphers --"
for cipher in RC4 DES 3DES NULL EXPORT; do
  if echo | openssl s_client -connect "${host}:${port}" -cipher "$cipher" 2>&1 | grep -qi "handshake\|connected"; then
    echo "$cipher: WEAK (enabled)"
  else
    echo "$cipher: disabled"
  fi
done
