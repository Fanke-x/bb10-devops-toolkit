#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# Config: BB10 环境下的健康检查
# 注意：BB10 网络受限，主要检查本地服务和系统状态

echo "== BB10 health check =="
echo "time: $(date)"
echo

# 检查本地 SSH 服务（如果在运行）
echo "=== System Services ==="
if pgrep -f sshd >/dev/null 2>&1; then
  echo "[OK]   SSH service is running"
else
  echo "[INFO] SSH service not detected (may be running in background)"
fi

# 检查磁盘使用情况
echo
echo "=== Disk Usage ==="
df -h 2>/dev/null | head -5 || echo "[FAIL] Cannot check disk usage"

# 检查内存使用情况
echo
echo "=== Memory Info ==="
free -h 2>/dev/null || echo "[INFO] Memory info not available"

# 检查网络连接（本地）
echo
echo "=== Network Status ==="
# 检查本地网络接口
ifconfig 2>/dev/null | grep -E "(inet|status)" | head -3 || echo "[INFO] Network interface info limited"

# 检查 DNS 解析（本地）
echo
echo "=== DNS Resolution ==="
if nslookup localhost 2>/dev/null | grep -q "127.0.0.1"; then
  echo "[OK]   Local DNS resolution works"
else
  echo "[INFO] DNS resolution check limited"
fi

# 检查关键进程
echo
echo "=== Key Processes ==="
ps aux 2>/dev/null | grep -E "(sshd|bash|tmux)" | grep -v grep | head -3 || echo "[INFO] Process list limited"

echo
echo "=== Health Check Complete ==="
