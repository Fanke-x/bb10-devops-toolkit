#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"
PYTHON3="/accounts/1000/shared/misc/berrycore/bin/python3"

# 2FA TOTP 验证器
# 用途：生成 TOTP (Time-based One-Time Password) 令牌
# 依赖：python3, openssl (用于 HMAC-SHA1)

DB="${HOME}/db/totp.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-}"

usage() {
  echo "BB10 TOTP 2FA Token Generator"
  echo "usage:"
  echo "  $0 add <name> <secret>    # 添加 TOTP 账户"
  echo "  $0 list                   # 列出所有账户"
  echo "  $0 generate <name>        # 生成指定账户的令牌"
  echo "  $0 generate-all           # 生成所有账户的令牌"
  echo "  $0 delete <name>          # 删除账户"
  echo "  $0 uri <name> <uri>       # 从 otpauth:// URI 添加账户"
  echo ""
  echo "Examples:"
  echo "  $0 add github JBSWY3DPEHPK3PXP"
  echo "  $0 uri myaccount otpauth://totp/MyAccount?secret=JBSWY3DPEHPK3PXP&issuer=Example"
  exit 2
}

# 初始化数据库
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS accounts(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  secret TEXT NOT NULL,
  issuer TEXT DEFAULT "",
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);
'

# Python TOTP 生成函数
generate_totp() {
  local secret="$1"
  $PYTHON3 -c "
import hmac
import hashlib
import time
import base64
import sys

def base32_decode(secret):
    alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'
    secret = secret.upper().rstrip('=')
    bits = ''
    for char in secret:
        if char in alphabet:
            bits += format(alphabet.index(char), '05b')
    while len(bits) % 8 != 0:
        bits = bits[:-5]
    return bytes(int(bits[i:i+8], 2) for i in range(0, len(bits), 8))

def generate_totp(secret, time_step=30, digits=6):
    try:
        key = base32_decode(secret)
        now = int(time.time())
        time_counter = now // time_step
        time_bytes = time_counter.to_bytes(8, 'big')

        hmac_hash = hmac.new(key, time_bytes, hashlib.sha1).digest()
        offset = hmac_hash[-1] & 0x0F
        code = ((hmac_hash[offset] & 0x7F) << 24) | \
               ((hmac_hash[offset + 1] & 0xFF) << 16) | \
               ((hmac_hash[offset + 2] & 0xFF) << 8) | \
               (hmac_hash[offset + 3] & 0xFF)
        return str(code % (10 ** digits)).zfill(digits)
    except Exception as e:
        return 'ERROR'

print(generate_totp('$secret'))
"
}

# URI 解析函数
parse_otpauth_uri() {
  local uri="$1"
  $PYTHON3 -c "
import urllib.parse
import sys

def parse_otpauth_uri(uri):
    if not uri.startswith('otpauth://totp/'):
        return 'ERROR|ERROR|ERROR'
    try:
        # 解析 URI
        parsed = urllib.parse.urlparse(uri)
        path = parsed.path.lstrip('/')
        query = urllib.parse.parse_qs(parsed.query)
        
        # 提取账户名和发行者
        if ':' in path:
            issuer, account = path.split(':', 1)
        else:
            issuer = ''
            account = path
            
        secret = query.get('secret', [''])[0].upper()
        issuer_param = query.get('issuer', [''])[0]
        
        if issuer_param:
            issuer = issuer_param
            
        print(f'{account}|{secret}|{issuer}')
    except Exception as e:
        print('ERROR|ERROR|ERROR', file=sys.stderr)

parse_otpauth_uri('$uri')
"
}

case "$action" in
  add)
    if [ $# -lt 3 ]; then
      usage
    fi
    name="$2"
    secret="$3"
    issuer="${4:-}"

    # 验证 secret 格式（base32）
    if ! $PYTHON3 -c "
import re
import sys
secret = sys.argv[1]
if re.match(r'^[A-Z2-7]+$', secret.upper()):
    sys.exit(0)
else:
    sys.exit(1)
" "$secret"; then
      echo "Error: Invalid base32 secret"
      exit 1
    fi

    sqlite3 "$DB" "INSERT OR REPLACE INTO accounts (name, secret, issuer) VALUES ('$name', '$secret', '$issuer');"
    echo "Added TOTP account: $name"

    # 立即生成一个令牌验证
    echo "Testing token generation..."
    token=$(generate_totp "$secret")
    if [ "$token" != "ERROR" ]; then
      echo "✓ Token generated successfully: $token"
    else
      echo "✗ Token generation failed"
    fi
    ;;

  list)
    echo "TOTP Accounts:"
    echo "NAME              ISSUER            SECRET"
    echo "------------------------------------------"
    sqlite3 "$DB" "SELECT name, issuer, secret FROM accounts ORDER BY name;" | while IFS='|' read -r name issuer secret; do
      # 隐藏大部分 secret，只显示前8个字符
      masked_secret="${secret:0:8}..."
      printf "%-17s %-17s %s\n" "$name" "$issuer" "$masked_secret"
    done
    ;;

  generate)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"

    row=$(sqlite3 "$DB" "SELECT secret, issuer FROM accounts WHERE name='$name';")
    if [ -z "$row" ]; then
      echo "Error: Account '$name' not found"
      exit 1
    fi

    secret=$(echo "$row" | cut -d'|' -f1)
    issuer=$(echo "$row" | cut -d'|' -f2)

    token=$(generate_totp "$secret")
    if [ "$token" = "ERROR" ]; then
      echo "Failed to generate token for $name"
      exit 1
    fi

    echo "$name ($issuer): $token"
    remaining=$($PYTHON3 -c "import time; print(30 - int(time.time()) % 30)")
    echo "Expires in: ${remaining} seconds"
    ;;

  generate-all)
    echo "Current TOTP Tokens:"
    echo "NAME              ISSUER            TOKEN     EXPIRES"
    echo "-----------------------------------------------------"
    sqlite3 "$DB" "SELECT name, issuer, secret FROM accounts ORDER BY name;" | while IFS='|' read -r name issuer secret; do
      token=$(generate_totp "$secret")
      remaining=$($PYTHON3 -c "import time; print(30 - int(time.time()) % 30)")
      if [ "$token" = "ERROR" ]; then
        token="ERROR"
        remaining="-"
      fi
      printf "%-17s %-17s %-8s %s\n" "$name" "$issuer" "$token" "${remaining}s"
    done
    ;;

  uri)
    if [ $# -lt 3 ]; then
      usage
    fi
    name="$2"
    uri="$3"

    if [[ "$uri" != otpauth://totp/* ]]; then
      echo "Error: Invalid otpauth URI format"
      exit 1
    fi

    parsed=$(parse_otpauth_uri "$uri")
    account_name=$(echo "$parsed" | cut -d'|' -f1)
    secret=$(echo "$parsed" | cut -d'|' -f2)
    issuer=$(echo "$parsed" | cut -d'|' -f3)

    if [ "$account_name" = "ERROR" ] || [ "$secret" = "ERROR" ]; then
      echo "Error: Failed to parse otpauth URI"
      exit 1
    fi

    # 如果提供了 name 参数，使用它；否则使用解析出的账户名
    if [ -n "$name" ] && [ "$name" != "uri" ]; then
      account_name="$name"
    fi

    sqlite3 "$DB" "INSERT OR REPLACE INTO accounts (name, secret, issuer) VALUES ('$account_name', '$secret', '$issuer');"
    echo "Added TOTP account from URI: $account_name"
    ;;

  delete)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    sqlite3 "$DB" "DELETE FROM accounts WHERE name='$name';"
    echo "Deleted TOTP account: $name"
    ;;

  *)
    usage
    ;;
esac
