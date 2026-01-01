#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 日志分析脚本
# 用途：对 access log 进行基础统计分析

log_file="${1:-}"

if [ -z "$log_file" ]; then
  echo "usage: $0 <log-file>" >&2
  echo "example: $0 ~/logs/access.log" >&2
  exit 2
fi

if [ ! -f "$log_file" ]; then
  echo "File not found: $log_file" >&2
  exit 1
fi

echo "== Log Analyzer =="
echo "file: $log_file"
echo "time: $(date)"
echo

total=$(wc -l < "$log_file")
echo "Total lines: $total"
echo

echo "== Top 10 IPs =="
awk '{print $1}' "$log_file" | sort | uniq -c | sort -rn | head -10
echo

echo "== Top 10 URLs =="
awk '{print $7}' "$log_file" 2>/dev/null | sort | uniq -c | sort -rn | head -10 || echo "(could not parse URLs)"
echo

echo "== HTTP Status Codes =="
awk '{print $9}' "$log_file" 2>/dev/null | grep -E '^[0-9]{3}$' | sort | uniq -c | sort -rn | head -10 || echo "(could not parse status codes)"
echo

echo "== Top 10 User Agents =="
awk -F'"' '{print $6}' "$log_file" 2>/dev/null | sort | uniq -c | sort -rn | head -10 || echo "(could not parse user agents)"
echo

echo "== Error Lines (4xx/5xx) =="
grep -E '" [45][0-9]{2} ' "$log_file" 2>/dev/null | tail -20 || echo "(no errors found)"
echo

echo "== Suspicious Patterns =="
echo "-- SQL Injection attempts --"
grep -iE "(union.*select|'.*or.*'|1=1|--)" "$log_file" 2>/dev/null | wc -l | xargs echo "Count:"
echo "-- XSS attempts --"
grep -iE "(<script|javascript:|onerror=|onload=)" "$log_file" 2>/dev/null | wc -l | xargs echo "Count:"
echo "-- Path Traversal --"
grep -E "(\.\.\/|\.\.\\\\)" "$log_file" 2>/dev/null | wc -l | xargs echo "Count:"
echo "-- Scanner/Bot patterns --"
grep -iE "(nikto|sqlmap|nmap|masscan|nuclei|dirbuster|gobuster)" "$log_file" 2>/dev/null | wc -l | xargs echo "Count:"
