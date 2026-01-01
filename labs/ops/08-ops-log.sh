#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

DB="${HOME}/db/ops.sqlite"
mkdir -p "${HOME}/db"

action="${1:-}"
host="${2:-}"
event="${3:-}"
status="${4:-}"

usage() {
  echo "usage:"
  echo "  $0 add <host> <event> <status>"
  echo "  $0 list [limit]"
  echo "  $0 search <keyword>"
  exit 2
}

sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS events(
  id INTEGER PRIMARY KEY,
  host TEXT,
  event TEXT,
  status TEXT,
  ts TEXT DEFAULT (datetime("now"))
);
'

case "$action" in
  add)
    [ -z "$host" ] || [ -z "$event" ] || [ -z "$status" ] && usage
    sqlite3 "$DB" "INSERT INTO events(host, event, status) VALUES('$host', '$event', '$status');"
    echo "logged: $host / $event / $status"
    ;;
  list)
    limit="${2:-20}"
    sqlite3 -header -column "$DB" "SELECT id, ts, host, event, status FROM events ORDER BY id DESC LIMIT $limit;"
    ;;
  search)
    keyword="${2:-}"
    [ -z "$keyword" ] && usage
    sqlite3 -header -column "$DB" "SELECT * FROM events WHERE host LIKE '%$keyword%' OR event LIKE '%$keyword%' ORDER BY id DESC LIMIT 50;"
    ;;
  *)
    usage
    ;;
esac
