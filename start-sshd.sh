#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

SSHD="/accounts/1000/shared/misc/berrycore/bin/sshd"
PORT="${1:-2022}"

BASE="$HOME/.sshd"
CONF="$BASE/sshd_config"
PID="$BASE/sshd.pid"
LOG="$BASE/sshd.log"

mkdir -p "$BASE"
chmod 700 "$BASE"


if [ ! -f "$BASE/ssh_host_rsa_key" ]; then
  /accounts/1000/shared/misc/berrycore/bin/ssh-keygen -t rsa -b 2048 -f "$BASE/ssh_host_rsa_key" -N ""
fi

if [ ! -f "$CONF" ]; then
  cat > "$CONF" <<EOF
Port $PORT
ListenAddress 0.0.0.0
Protocol 2

HostKey $BASE/ssh_host_rsa_key

PidFile $PID
LogLevel VERBOSE

PasswordAuthentication no
ChallengeResponseAuthentication no
UsePAM no

PubkeyAuthentication yes
AuthorizedKeysFile $HOME/.ssh/authorized_keys

PermitRootLogin no
PermitEmptyPasswords no

Subsystem sftp internal-sftp
EOF
fi


if [ -f "$PID" ] && kill -0 "$(cat "$PID")" 2>/dev/null; then
  echo "sshd already running (pid $(cat "$PID"))"
  exit 0
fi


nohup "$SSHD" -D -e -f "$CONF" >>"$LOG" 2>&1 &

sleep 0.2
if [ -f "$PID" ]; then
  echo "sshd started (pid $(cat "$PID")), port $PORT"
else
  echo "sshd start attempted, but pid not found. Check log: $LOG"
fi