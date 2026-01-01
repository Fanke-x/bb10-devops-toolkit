#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# CI/CD 监控工具
# 用途：监控 GitHub Actions 和 Jenkins 构建状态
# 依赖：curl, jq, sqlite3

DB="${HOME}/db/cicd.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-}"

usage() {
  echo "BB10 CI/CD Monitor"
  echo "usage:"
  echo "  $0 add-github <name> <owner> <repo> <token>    # 添加 GitHub 项目"
  echo "  $0 add-jenkins <name> <url> <user> <token>     # 添加 Jenkins 项目"
  echo "  $0 list                                       # 列出所有项目"
  echo "  $0 status <name>                               # 查看项目状态"
  echo "  $0 status-all                                  # 查看所有项目状态"
  echo "  $0 builds <name> [count]                       # 查看构建历史"
  echo "  $0 delete <name>                               # 删除项目"
  echo ""
  echo "Examples:"
  echo "  $0 add-github myproject myorg myrepo ghp_123456..."
  echo "  $0 add-jenkins myci https://ci.example.com admin token123"
  echo "  $0 status myproject"
  exit 2
}

# 初始化数据库
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS projects(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  platform TEXT NOT NULL,
  url TEXT,
  owner TEXT,
  repo TEXT,
  username TEXT,
  token TEXT NOT NULL,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  last_check TEXT
);
'

# GitHub API 调用函数
github_api() {
  local endpoint="$1"
  local token="$2"
  curl -s -H "Authorization: token $token" \
       -H "Accept: application/vnd.github.v3+json" \
       "https://api.github.com$endpoint"
}

# Jenkins API 调用函数
jenkins_api() {
  local url="$1"
  local user="$2"
  local token="$3"
  local endpoint="$4"
  curl -s -u "$user:$token" "$url$endpoint"
}

# 获取 Jenkins 作业状态
get_jenkins_status() {
  local url="$1"
  local user="$2"
  local token="$3"
  local job_name="$4"
  
  response=$(jenkins_api "$url" "$user" "$token" "/job/$job_name/api/json")
  if echo "$response" | jq -e '.color' >/dev/null 2>&1; then
    color=$(echo "$response" | jq -r '.color')
    case "$color" in
      "blue"|"blue_anime")
        echo "success|Build successful"
        ;;
      "red"|"red_anime")
        echo "failure|Build failed"
        ;;
      "yellow"|"yellow_anime")
        echo "unstable|Build unstable"
        ;;
      "grey"|"grey_anime")
        echo "building|Build in progress"
        ;;
      *)
        echo "unknown|Unknown status: $color"
        ;;
    esac
  else
    echo "error|API call failed or Jenkins not accessible"
  fi
}

case "$action" in
  add-github)
    if [ $# -lt 5 ]; then
      usage
    fi
    name="$2"
    owner="$3"
    repo="$4"
    token="$5"
    
    sqlite3 "$DB" "INSERT OR REPLACE INTO projects (name, platform, owner, repo, token) VALUES ('$name', 'github', '$owner', '$repo', '$token');"
    echo "Added GitHub project: $name ($owner/$repo)"
    ;;

  add-jenkins)
    if [ $# -lt 5 ]; then
      usage
    fi
    name="$2"
    url="$3"
    user="$4"
    token="$5"
    
    sqlite3 "$DB" "INSERT OR REPLACE INTO projects (name, platform, url, username, token) VALUES ('$name', 'jenkins', '$url', '$user', '$token');"
    echo "Added Jenkins project: $name ($url)"
    ;;

  list)
    echo "CI/CD Projects:"
    echo "NAME              PLATFORM        URL/REPO                        STATUS"
    echo "------------------------------------------------------------------------"
    sqlite3 "$DB" "SELECT name, platform, url, owner, repo FROM projects ORDER BY name;" | while IFS='|' read -r name platform url owner repo; do
      if [ "$platform" = "github" ]; then
        location="$owner/$repo"
      else
        location="$url"
      fi
      printf "%-17s %-15s %-30s %s\n" "$name" "$platform" "$location" "configured"
    done
    ;;

  status)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    
    row=$(sqlite3 "$DB" "SELECT platform, url, owner, repo, username, token FROM projects WHERE name='$name' LIMIT 1;")
    if [ -z "$row" ]; then
      echo "Project not found: $name"
      exit 1
    fi
    
    platform=$(echo "$row" | cut -d'|' -f1)
    url=$(echo "$row" | cut -d'|' -f2)
    owner=$(echo "$row" | cut -d'|' -f3)
    repo=$(echo "$row" | cut -d'|' -f4)
    username=$(echo "$row" | cut -d'|' -f5)
    token=$(echo "$row" | cut -d'|' -f6)
    
    echo "Status for $name:"
    echo "=================================================================="
    
    case "$platform" in
      github)
        response=$(github_api "/repos/${owner}/${repo}/actions/runs?per_page=1" "$token")
        if echo "$response" | jq -e '.workflow_runs[0]' >/dev/null 2>&1; then
          status=$(echo "$response" | jq -r '.workflow_runs[0].status')
          conclusion=$(echo "$response" | jq -r '.workflow_runs[0].conclusion // "running"')
          updated=$(echo "$response" | jq -r '.workflow_runs[0].updated_at')
          echo "📊 GitHub Actions: $status / $conclusion"
          echo "📅 Last updated: $updated"
        else
          echo "❌ Failed to fetch GitHub status"
        fi
        ;;
      jenkins)
        status_info=$(get_jenkins_status "$url" "$username" "$token" "$name")
        status=$(echo "$status_info" | cut -d'|' -f1)
        message=$(echo "$status_info" | cut -d'|' -f2)
        echo "📊 Jenkins: $message"
        ;;
    esac
    
    sqlite3 "$DB" "UPDATE projects SET last_check=CURRENT_TIMESTAMP WHERE name='$name';"
    ;;

  status-all)
    echo "All CI/CD Project Status:"
    echo "=================================================================="
    sqlite3 "$DB" "SELECT name FROM projects ORDER BY name;" | while read -r name; do
      echo ""
      "$0" status "$name"
    done
    ;;

  builds)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    count="${3:-5}"
    
    row=$(sqlite3 "$DB" "SELECT platform, url, owner, repo, username, token FROM projects WHERE name='$name' LIMIT 1;")
    if [ -z "$row" ]; then
      echo "Project not found: $name"
      exit 1
    fi
    
    platform=$(echo "$row" | cut -d'|' -f1)
    url=$(echo "$row" | cut -d'|' -f2)
    owner=$(echo "$row" | cut -d'|' -f3)
    repo=$(echo "$row" | cut -d'|' -f4)
    username=$(echo "$row" | cut -d'|' -f5)
    token=$(echo "$row" | cut -d'|' -f6)
    
    echo "Recent builds for $name:"
    echo "=================================================================="
    
    case "$platform" in
      github)
        response=$(github_api "/repos/${owner}/${repo}/actions/runs?per_page=$count" "$token")
        if echo "$response" | jq -e '.workflow_runs' >/dev/null 2>&1; then
          echo "$response" | jq -r '.workflow_runs[] | "\(.created_at) | \(.name) | \(.head_branch) | \(.status) | \(.conclusion // \"running\")"' | while IFS='|' read -r date workflow branch status conclusion; do
            printf "📋 %s | %-20s | %-15s | %-8s | %s\n" "$date" "$workflow" "$branch" "$status" "$conclusion"
          done
        else
          echo "❌ Failed to fetch GitHub builds"
        fi
        ;;
      jenkins)
        # Jenkins 构建历史获取较为复杂，这里简化处理
        echo "📋 Jenkins build history not implemented yet"
        echo "   Use Jenkins web interface for detailed build history"
        ;;
    esac
    ;;

  delete)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    sqlite3 "$DB" "DELETE FROM projects WHERE name='$name';"
    echo "Deleted CI/CD project: $name"
    ;;

  *)
    usage
    ;;
esac
