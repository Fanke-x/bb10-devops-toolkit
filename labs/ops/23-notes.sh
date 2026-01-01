#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# 快速笔记 / 命令片段收藏
# 用途：随时记录想法、命令、代码片段

export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

DB="${HOME}/db/notes.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-}"

usage() {
  echo "usage:"
  echo "  $0 add <title> [tags]        # 添加笔记（从 stdin 读取内容）"
  echo "  $0 quick <content>           # 快速添加一行笔记"
  echo "  $0 list [tag]                # 列出笔记"
  echo "  $0 show <id>                 # 查看笔记"
  echo "  $0 search <keyword>          # 搜索"
  echo "  $0 delete <id>               # 删除"
  echo "  $0 tags                      # 列出所有标签"
  echo
  echo "example:"
  echo "  echo 'curl -X POST ...' | $0 add 'API 调用示例' 'curl,api'"
  echo "  $0 quick '记得检查服务器日志'"
  exit 2
}

# 初始化
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS notes(
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  tags TEXT DEFAULT "",
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);
'

case "$action" in
  add)
    title="${2:-}"
    tags="${3:-}"
    [ -z "$title" ] && usage
    
    echo "Enter content (Ctrl-D to finish):"
    content=$(cat)
    
    # 转义
    title_escaped=$(echo "$title" | sed "s/'/''/g")
    content_escaped=$(echo "$content" | sed "s/'/''/g")
    tags_escaped=$(echo "$tags" | sed "s/'/''/g")
    
    sqlite3 "$DB" "INSERT INTO notes(title, content, tags) VALUES('$title_escaped', '$content_escaped', '$tags_escaped');"
    echo "Note saved!"
    ;;
    
  quick)
    shift
    content="$*"
    [ -z "$content" ] && usage
    
    title=$(echo "$content" | head -c 50)
    content_escaped=$(echo "$content" | sed "s/'/''/g")
    
    sqlite3 "$DB" "INSERT INTO notes(title, content, tags) VALUES('$content_escaped', '$content_escaped', 'quick');"
    echo "Quick note saved!"
    ;;
    
  list)
    tag="${2:-}"
    if [ -n "$tag" ]; then
      sqlite3 -header -column "$DB" "SELECT id, title, tags, created_at FROM notes WHERE tags LIKE '%$tag%' ORDER BY id DESC LIMIT 50;"
    else
      sqlite3 -header -column "$DB" "SELECT id, title, tags, created_at FROM notes ORDER BY id DESC LIMIT 50;"
    fi
    ;;
    
  show)
    id="${2:-}"
    [ -z "$id" ] && usage
    
    echo "== Note #$id =="
    sqlite3 "$DB" "SELECT '# ' || title || char(10) || 'Tags: ' || tags || char(10) || 'Created: ' || created_at || char(10) || char(10) || content FROM notes WHERE id=$id;"
    ;;
    
  search)
    keyword="${2:-}"
    [ -z "$keyword" ] && usage
    
    echo "== Search: $keyword =="
    sqlite3 -header -column "$DB" "SELECT id, title, tags, created_at FROM notes WHERE title LIKE '%$keyword%' OR content LIKE '%$keyword%' OR tags LIKE '%$keyword%' ORDER BY id DESC LIMIT 50;"
    ;;
    
  delete)
    id="${2:-}"
    [ -z "$id" ] && usage
    
    echo -n "Delete note #$id? (y/N): "
    read -r confirm
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
      sqlite3 "$DB" "DELETE FROM notes WHERE id=$id;"
      echo "Deleted"
    else
      echo "Cancelled"
    fi
    ;;
    
  tags)
    echo "== All Tags =="
    sqlite3 "$DB" "SELECT tags FROM notes WHERE tags != '';" | tr ',' '\n' | sort | uniq -c | sort -rn
    ;;
    
  *)
    usage
    ;;
esac
