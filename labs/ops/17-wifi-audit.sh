#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# Wi-Fi 安全快速审计（BB10 简化版）
# 用途：连上新 Wi-Fi 后快速检测网络安全状况

export OPENSSL_CONF=/dev/null
# Add berrycore tools to PATH
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

echo "== Wi-Fi Security Audit =="
echo "time: $(date)"
echo

echo "== 1. Network Info =="
echo "-- IP / Gateway --"
# BB10 可能没有 ip 命令，尝试多种方式
ifconfig 2>/dev/null | grep -E "inet |netmask" | sed -n '1,5p' || echo "(ifconfig not available)"
echo

# 尝试获取网关（BB10 兼容）
gateway=""
# 从路由表获取（如果有 netstat）
if command -v netstat >/dev/null 2>&1; then
  gateway=$(netstat -rn 2>/dev/null | grep "^0.0.0.0" | awk '{print $2}' | sed -n '1p' || true)
fi
# 如果没找到，尝试常见网关
if [ -z "$gateway" ] || [ "$gateway" = "0.0.0.0" ]; then
  current_ip=$(ifconfig 2>/dev/null | grep "inet " | grep -v "127.0.0.1" | awk '{print $2}' | sed -n '1p' || echo "")
  if [ -n "$current_ip" ]; then
    # 从 IP 推断网关（假设 /24 子网）
    gateway=$(echo "$current_ip" | sed 's/\.[0-9]*$/.1/')
  fi
fi

if [ -n "$gateway" ]; then
  echo "Detected gateway: $gateway"
else
  echo "Detected gateway: unknown"
fi
echo

echo "== 2. Gateway Ports =="
if [ -n "$gateway" ] && [ "$gateway" != "unknown" ]; then
  echo "Testing common ports on gateway ($gateway):"
  for port in 22 23 53 80 443 8080 8443; do
    # BB10 没有 /dev/tcp，使用 curl 测试
    if curl -sS --max-time 2 "http://${gateway}:${port}/" >/dev/null 2>&1; then
      echo "[$port] open"
    else
      echo "[$port] closed"
    fi
  done
else
  echo "(gateway not detected)"
fi
echo

echo "== 3. DNS Leak / Hijack Test =="
echo "-- Testing DNS resolution --"
echo "[INFO] BB10 network restrictions limit advanced DNS testing"
echo "[INFO] Basic connectivity check:"
# 简单连接测试（BB10 ping 可能受限）
ping_test=$(ping -c 1 -W 2 8.8.8.8 2>&1 | grep -q "1 received" && echo "OK" || echo "failed")
echo "  Ping 8.8.8.8: $ping_test"
echo

echo "-- Comparing DNS servers --"
echo "[INFO] DNS server comparison not available on BB10"
echo "  default -> N/A (BB10 restricted)"
echo "  8.8.8.8 -> N/A (BB10 restricted)"
echo "  1.1.1.1 -> N/A (BB10 restricted)"
echo

echo "== 4. Captive Portal Detection =="
echo "[INFO] Captive portal detection not available on BB10"
echo "[INFO] Manual browser check recommended for login pages"
echo

echo "== 5. HTTPS Interception Test =="
echo "[INFO] HTTPS interception test limited on BB10"
echo "[INFO] Manual certificate inspection recommended"
echo

echo "== 6. Public IP =="
echo "[INFO] Public IP detection not available on BB10"
echo "Public IP: N/A (BB10 restricted)"
echo

echo "== Audit Complete =="
