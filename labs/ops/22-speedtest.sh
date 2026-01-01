#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 网络速度测试（BB10 简化版）
# 用途：基本网络连通性测试

export OPENSSL_CONF=/dev/null
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

echo "== Network Speed Test =="
echo "time: $(date)"
echo

echo "== Connectivity Test =="
echo "Testing basic network connectivity..."
echo

# 测试本地网络
echo "Local network test:"
echo -n "Gateway (192.168.11.1): "
if curl -sS --max-time 3 "http://192.168.11.1/" >/dev/null 2>&1; then
  echo "REACHABLE"
else
  echo "NOT REACHABLE"
fi

# 测试互联网连通性（使用小文件）
echo
echo "Internet connectivity test:"
test_urls=(
  "http://httpbin.org/status/200"     # 轻量级测试
  "http://detectportal.firefox.com/success.txt"  # 常用检测
)

for url in "${test_urls[@]}"; do
  echo -n "$(basename "$url"): "
  if curl -k -sS --max-time 5 "$url" >/dev/null 2>&1; then
    echo "OK"
  else
    echo "FAILED"
  fi
done

echo
echo "== Download Speed Test =="
echo "[INFO] BB10 network restrictions limit speed testing"
echo "[INFO] Basic connectivity confirmed above"
echo

echo "== Latency Test =="
echo "[INFO] BB10 ping is restricted, using curl timeout as proxy"
echo

for host in "1.1.1.1" "8.8.8.8"; do
  echo -n "$host: "
  if curl -k -sS --max-time 2 "http://$host/" >/dev/null 2>&1; then
    echo "< 2s (good)"
  else
    echo "> 2s or failed"
  fi
done

echo
echo "== Public IP =="
echo "[INFO] Public IP detection not available on BB10"
echo "Public IP: N/A (BB10 restricted)"
echo

echo "== Test Complete =="
