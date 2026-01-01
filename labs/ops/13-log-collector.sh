#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 日志采集脚本
# 用途：从远程服务器拉取日志到本地

remote="${1:-}"
log_path="${2:-}"
local_dir="${3:-$HOME/logs/collected}"

usage() {
  echo "usage: $0 <user@host> <remote-log-path> [local-dir]" >&2
  echo "example: $0 user@server /var/log/nginx/access.log" >&2
  echo "example: $0 user@server '/var/log/nginx/*.log' ~/logs" >&2
  exit 2
}

[ -z "$remote" ] || [ -z "$log_path" ] && usage

mkdir -p "$local_dir"

ts="$(date +%Y%m%d_%H%M%S)"
host_short=$(echo "$remote" | sed 's/.*@//' | sed 's/[^a-zA-Z0-9]/_/g')
out_dir="${local_dir}/${host_short}_${ts}"
mkdir -p "$out_dir"

echo "== Log Collector =="
echo "remote: $remote"
echo "path: $log_path"
echo "local: $out_dir"
echo "time: $(date)"
echo

echo "Fetching logs..."
scp -r "${remote}:${log_path}" "$out_dir/" 2>&1 || {
  echo "scp failed, trying rsync..."
  rsync -avz -e ssh "${remote}:${log_path}" "$out_dir/" 2>&1 || {
    echo "rsync also failed"
    exit 1
  }
}

echo
echo "Downloaded to: $out_dir"
ls -la "$out_dir"

echo
echo "Quick stats:"
total_lines=$(wc -l "$out_dir"/* 2>/dev/null | tail -1 | awk '{print $1}' || echo "0")
total_size=$(du -sh "$out_dir" 2>/dev/null | awk '{print $1}' || echo "0")
echo "  Total lines: $total_lines"
echo "  Total size: $total_size"
