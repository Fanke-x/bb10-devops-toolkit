#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# 数据库工具
# 用途：多数据库查询和备份工具
# 依赖：mysql, postgresql, sqlite3

DB="${HOME}/db/databases.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-}"

usage() {
  echo "BB10 Database Tools"
  echo "usage:"
  echo "  $0 add <name> <type> <host> <port> <db> <user> <pass>  # 添加数据库连接"
  echo "  $0 list                                               # 列出所有连接"
  echo "  $0 query <name> <sql>                                 # 执行查询"
  echo "  $0 tables <name>                                      # 列出表"
  echo "  $0 backup <name> <table>                              # 备份表"
  echo "  $0 delete <name>                                      # 删除连接"
  echo ""
  echo "Supported types: mysql, postgresql, sqlite"
  echo ""
  echo "Examples:"
  echo "  $0 add mydb mysql 192.168.1.100 3306 myapp root mypass"
  echo "  $0 add localdb sqlite /path/to/db.sqlite '' local '' ''"
  echo "  $0 query mydb 'SELECT * FROM users LIMIT 5;'"
  echo "  $0 tables mydb"
  exit 2
}

# 初始化数据库
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS connections(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  type TEXT NOT NULL,
  host TEXT NOT NULL,
  port INTEGER,
  database TEXT,
  username TEXT,
  password TEXT,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);
'

# 执行数据库查询
db_query() {
  local name="$1"
  local query="$2"
  
  row=$(sqlite3 "$DB" "SELECT type, host, port, database, username, password FROM connections WHERE name='$name' LIMIT 1;")
  if [ -z "$row" ]; then
    echo "Database connection not found: $name"
    return 1
  fi
  
  type=$(echo "$row" | cut -d'|' -f1)
  host=$(echo "$row" | cut -d'|' -f2)
  port=$(echo "$row" | cut -d'|' -f3)
  database=$(echo "$row" | cut -d'|' -f4)
  username=$(echo "$row" | cut -d'|' -f5)
  password=$(echo "$row" | cut -d'|' -f6)
  
  case "$type" in
    mysql)
      mysql -h"$host" -P"$port" -u"$username" -p"$password" -D"$database" -e "$query" 2>/dev/null
      ;;
    postgresql)
      PGPASSWORD="$password" psql -h "$host" -p "$port" -U "$username" -d "$database" -c "$query" 2>/dev/null
      ;;
    sqlite)
      sqlite3 "$host" "$query" 2>/dev/null
      ;;
    *)
      echo "Unsupported database type: $type"
      return 1
      ;;
  esac
}

case "$action" in
  add)
    if [ $# -lt 8 ]; then
      usage
    fi
    name="$2"
    type="$3"
    host="$4"
    port="$5"
    database="$6"
    username="$7"
    password="$8"
    
    case "$type" in
      mysql|postgresql|sqlite)
        ;;
      *)
        echo "Error: Unsupported database type '$type'"
        echo "Supported types: mysql, postgresql, sqlite"
        exit 1
        ;;
    esac
    
    sqlite3 "$DB" "INSERT OR REPLACE INTO connections (name, type, host, port, database, username, password) VALUES ('$name', '$type', '$host', $port, '$database', '$username', '$password');"
    echo "Added database connection: $name ($type)"
    ;;

  list)
    echo "Database Connections:"
    echo "NAME              TYPE            HOST:PORT               DATABASE"
    echo "------------------------------------------------------------------"
    sqlite3 "$DB" "SELECT name, type, host, port, database FROM connections ORDER BY name;" | while IFS='|' read -r name type host port database; do
      printf "%-17s %-15s %-23s %s\n" "$name" "$type" "${host}:${port}" "$database"
    done
    ;;

  query)
    if [ $# -lt 3 ]; then
      usage
    fi
    name="$2"
    shift 2
    query="$*"
    
    echo "Query result for $name:"
    echo "=================================================================="
    if db_query "$name" "$query"; then
      echo ""
      echo "✓ Query executed successfully"
    else
      echo "✗ Query failed"
    fi
    ;;

  tables)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    
    row=$(sqlite3 "$DB" "SELECT type FROM connections WHERE name='$name' LIMIT 1;")
    if [ -z "$row" ]; then
      echo "Database connection not found: $name"
      exit 1
    fi
    
    type="$row"
    
    echo "Tables in $name:"
    echo "=================================================================="
    
    case "$type" in
      mysql)
        db_query "$name" "SHOW TABLES;"
        ;;
      postgresql)
        db_query "$name" "SELECT tablename FROM pg_tables WHERE schemaname = 'public';"
        ;;
      sqlite)
        db_query "$name" ".tables"
        ;;
    esac
    ;;

  backup)
    if [ $# -lt 3 ]; then
      usage
    fi
    name="$2"
    table="$3"
    
    row=$(sqlite3 "$DB" "SELECT type, host, port, database, username, password FROM connections WHERE name='$name' LIMIT 1;")
    if [ -z "$row" ]; then
      echo "Database connection not found: $name"
      exit 1
    fi
    
    type=$(echo "$row" | cut -d'|' -f1)
    host=$(echo "$row" | cut -d'|' -f2)
    port=$(echo "$row" | cut -d'|' -f3)
    database=$(echo "$row" | cut -d'|' -f4)
    username=$(echo "$row" | cut -d'|' -f5)
    password=$(echo "$row" | cut -d'|' -f6)
    
    timestamp=$(date +%Y%m%d_%H%M%S)
    backup_file="${HOME}/backups/${name}_${table}_${timestamp}.sql"
    mkdir -p "$(dirname "$backup_file")"
    
    echo "Backing up table '$table' from $name to $backup_file..."
    
    case "$type" in
      mysql)
        mysqldump -h"$host" -P"$port" -u"$username" -p"$password" "$database" "$table" > "$backup_file" 2>/dev/null
        ;;
      postgresql)
        PGPASSWORD="$password" pg_dump -h "$host" -p "$port" -U "$username" -t "$table" "$database" > "$backup_file" 2>/dev/null
        ;;
      sqlite)
        sqlite3 "$host" ".dump $table" > "$backup_file" 2>/dev/null
        ;;
    esac
    
    if [ $? -eq 0 ] && [ -s "$backup_file" ]; then
      echo "✓ Backup completed: $backup_file"
      echo "   Size: $(ls -lh "$backup_file" | awk '{print $5}')"
    else
      echo "✗ Backup failed"
      rm -f "$backup_file"
    fi
    ;;

  delete)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    sqlite3 "$DB" "DELETE FROM connections WHERE name='$name';"
    echo "Deleted database connection: $name"
    ;;

  *)
    usage
    ;;
esac
