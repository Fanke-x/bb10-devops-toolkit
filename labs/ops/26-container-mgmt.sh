#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# 容器管理工具
# 用途：远程管理 Docker/Podman 容器
# 依赖：ssh, sqlite3

DB="${HOME}/db/containers.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-}"

usage() {
  echo "BB10 Container Management Tool"
  echo "usage:"
  echo "  $0 add-host <name> <host> <port> <user> <keyfile>  # 添加容器主机"
  echo "  $0 list-hosts                                      # 列出所有主机"
  echo "  $0 ps <host>                                       # 列出容器"
  echo "  $0 images <host>                                   # 列出镜像"
  echo "  $0 logs <host> <container> [lines]                 # 查看容器日志"
  echo "  $0 exec <host> <container> <command>               # 在容器中执行命令"
  echo "  $0 stats <host>                                    # 查看容器统计"
  echo "  $0 delete-host <name>                              # 删除主机"
  echo ""
  echo "Examples:"
  echo "  $0 add-host docker-prod 192.168.1.100 22 root ~/.ssh/id_rsa"
  echo "  $0 ps docker-prod"
  echo "  $0 logs docker-prod myapp 100"
  echo "  $0 exec docker-prod myapp 'ps aux'"
  exit 2
}

# 初始化数据库
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS hosts(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  host TEXT NOT NULL,
  port INTEGER DEFAULT 22,
  user TEXT NOT NULL,
  keyfile TEXT NOT NULL,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);
'

# SSH 命令执行函数
ssh_cmd() {
  local host_name="$1"
  local cmd="$2"
  
  # 从数据库获取主机信息
  local host_info
  host_info=$(sqlite3 "$DB" "SELECT host, port, user, keyfile FROM hosts WHERE name='$host_name';")
  
  if [ -z "$host_info" ]; then
    echo "Error: Host '$host_name' not found"
    return 1
  fi
  
  local host port user keyfile
  IFS='|' read -r host port user keyfile <<< "$host_info"
  
  # 执行 SSH 命令
  ssh -o StrictHostKeyChecking=no \
      -o UserKnownHostsFile=/dev/null \
      -o LogLevel=ERROR \
      -i "$keyfile" \
      -p "$port" \
      "$user@$host" "$cmd"
}

case "$action" in
  add-host)
    if [ $# -lt 6 ]; then
      usage
    fi
    name="$2"
    host="$3"
    port="$4"
    user="$5"
    keyfile="$6"
    
    if [ ! -f "$keyfile" ]; then
      echo "Error: Key file '$keyfile' not found"
      exit 1
    fi
    
    sqlite3 "$DB" "INSERT OR REPLACE INTO hosts (name, host, port, user, keyfile) VALUES ('$name', '$host', $port, '$user', '$keyfile');"
    echo "Added container host: $name ($user@$host:$port)"
    ;;

  list-hosts)
    echo "Container Hosts:"
    echo "NAME              HOST                    PORT  USER"
    echo "-----------------------------------------------------"
    sqlite3 "$DB" "SELECT name, host, port, user FROM hosts ORDER BY name;" | while IFS='|' read -r name host port user; do
      printf "%-17s %-23s %-5s %s\n" "$name" "$host" "$port" "$user"
    done
    ;;

  ps)
    if [ $# -lt 2 ]; then
      usage
    fi
    host="$2"
    
    echo "Containers on $host:"
    echo "CONTAINER ID    IMAGE               COMMAND             STATUS              PORTS"
    echo "-----------------------------------------------------------------------------------"
    ssh_cmd "$host" "docker ps --format 'table {{.ID}}\t{{.Image}}\t{{.Command}}\t{{.Status}}\t{{.Ports}}'" 2>/dev/null || \
    ssh_cmd "$host" "podman ps --format 'table {{.ID}}\t{{.Image}}\t{{.Command}}\t{{.Status}}\t{{.Ports}}'" 2>/dev/null || \
    echo "No containers found or docker/podman not available"
    ;;

  images)
    if [ $# -lt 2 ]; then
      usage
    fi
    host="$2"
    
    echo "Images on $host:"
    echo "REPOSITORY          TAG                 IMAGE ID            SIZE"
    echo "------------------------------------------------------------------"
    ssh_cmd "$host" "docker images --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}'" 2>/dev/null || \
    ssh_cmd "$host" "podman images --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}'" 2>/dev/null || \
    echo "No images found or docker/podman not available"
    ;;

  logs)
    if [ $# -lt 3 ]; then
      usage
    fi
    host="$2"
    container="$3"
    lines="${4:-50}"
    
    echo "Logs from container $container on $host (last $lines lines):"
    echo "=================================================================="
    ssh_cmd "$host" "docker logs --tail $lines $container 2>&1" || \
    ssh_cmd "$host" "podman logs --tail $lines $container 2>&1" || \
    echo "Failed to get logs - container may not exist or docker/podman not available"
    ;;

  exec)
    if [ $# -lt 4 ]; then
      usage
    fi
    host="$2"
    container="$3"
    shift 3
    cmd="$*"
    
    echo "Executing in container $container on $host:"
    echo "Command: $cmd"
    echo "=================================================================="
    ssh_cmd "$host" "docker exec $container $cmd 2>&1" || \
    ssh_cmd "$host" "podman exec $container $cmd 2>&1" || \
    echo "Failed to execute command - container may not exist or docker/podman not available"
    ;;

  stats)
    if [ $# -lt 2 ]; then
      usage
    fi
    host="$2"
    
    echo "Container stats on $host:"
    echo "CONTAINER           CPU %               MEM USAGE / LIMIT     NET I/O             BLOCK I/O"
    echo "----------------------------------------------------------------------------------------------"
    ssh_cmd "$host" "docker stats --no-stream --format 'table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}\t{{.BlockIO}}'" 2>/dev/null || \
    ssh_cmd "$host" "podman stats --no-stream --format 'table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}\t{{.BlockIO}}'" 2>/dev/null || \
    echo "Failed to get stats - docker/podman not available or no running containers"
    ;;

  delete-host)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    sqlite3 "$DB" "DELETE FROM hosts WHERE name='$name';"
    echo "Deleted container host: $name"
    ;;

  *)
    usage
    ;;
esac
