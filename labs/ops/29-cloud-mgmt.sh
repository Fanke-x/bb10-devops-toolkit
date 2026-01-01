#!/accounts/1000/shared/misc/berrycore/bin/bash
set -euo pipefail

# BB10 兼容性设置
export PATH="$PATH:/accounts/1000/shared/misc/berrycore/bin"

# 云管理工具
# 用途：AWS/GCP/Azure 云资源管理
# 依赖：aws, gcloud, az

DB="${HOME}/db/cloud.sqlite"
mkdir -p "$(dirname "$DB")"

action="${1:-}"

usage() {
  echo "BB10 Cloud Management Tools"
  echo "usage:"
  echo "  $0 add <name> <provider> <region> <key_id> <secret>  # 添加云账户 (AWS)"
  echo "  $0 add <name> gcp <project> <key_file>              # 添加GCP账户"
  echo "  $0 add <name> azure <subscription> <client_id> <client_secret> <tenant>  # 添加Azure账户"
  echo "  $0 list                                             # 列出所有账户"
  echo "  $0 instances <name>                                 # 列出实例"
  echo "  $0 buckets <name>                                   # 列出存储桶"
  echo "  $0 create-instance <name> <type> <ami>              # 创建实例 (AWS)"
  echo "  $0 delete <name>                                    # 删除账户"
  echo ""
  echo "Supported providers: aws, gcp, azure"
  echo ""
  echo "Examples:"
  echo "  $0 add myaws aws us-east-1 AKIAIOSFODNN7EXAMPLE wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
  echo "  $0 add mygcp gcp my-project-123 /path/to/key.json"
  echo "  $0 instances myaws"
  exit 2
}

# 初始化数据库
sqlite3 "$DB" '
CREATE TABLE IF NOT EXISTS accounts(
  id INTEGER PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  provider TEXT NOT NULL,
  region TEXT,
  project TEXT,
  subscription TEXT,
  key_id TEXT,
  secret_key TEXT,
  key_file TEXT,
  client_id TEXT,
  client_secret TEXT,
  tenant_id TEXT,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);
'

# 设置云环境变量
set_cloud_env() {
  local name="$1"
  
  row=$(sqlite3 "$DB" "SELECT provider, region, project, subscription, key_id, secret_key, key_file, client_id, client_secret, tenant_id FROM accounts WHERE name='$name' LIMIT 1;")
  if [ -z "$row" ]; then
    echo "Cloud account not found: $name"
    return 1
  fi
  
  provider=$(echo "$row" | cut -d'|' -f1)
  region=$(echo "$row" | cut -d'|' -f2)
  project=$(echo "$row" | cut -d'|' -f3)
  subscription=$(echo "$row" | cut -d'|' -f4)
  key_id=$(echo "$row" | cut -d'|' -f5)
  secret_key=$(echo "$row" | cut -d'|' -f6)
  key_file=$(echo "$row" | cut -d'|' -f7)
  client_id=$(echo "$row" | cut -d'|' -f8)
  client_secret=$(echo "$row" | cut -d'|' -f9)
  tenant_id=$(echo "$row" | cut -d'|' -f10)
  
  case "$provider" in
    aws)
      export AWS_ACCESS_KEY_ID="$key_id"
      export AWS_SECRET_ACCESS_KEY="$secret_key"
      export AWS_DEFAULT_REGION="$region"
      ;;
    gcp)
      export GOOGLE_CLOUD_PROJECT="$project"
      export GOOGLE_APPLICATION_CREDENTIALS="$key_file"
      ;;
    azure)
      export AZURE_SUBSCRIPTION_ID="$subscription"
      export AZURE_CLIENT_ID="$client_id"
      export AZURE_CLIENT_SECRET="$client_secret"
      export AZURE_TENANT_ID="$tenant_id"
      ;;
  esac
}

case "$action" in
  add)
    if [ $# -lt 4 ]; then
      usage
    fi
    name="$2"
    provider="$3"
    
    case "$provider" in
      aws)
        if [ $# -lt 6 ]; then
          echo "Usage: $0 add <name> aws <region> <key_id> <secret_key>"
          exit 1
        fi
        region="$4"
        key_id="$5"
        secret_key="$6"
        sqlite3 "$DB" "INSERT OR REPLACE INTO accounts (name, provider, region, key_id, secret_key) VALUES ('$name', '$provider', '$region', '$key_id', '$secret_key');"
        ;;
      gcp)
        if [ $# -lt 5 ]; then
          echo "Usage: $0 add <name> gcp <project> <key_file>"
          exit 1
        fi
        project="$4"
        key_file="$5"
        sqlite3 "$DB" "INSERT OR REPLACE INTO accounts (name, provider, project, key_file) VALUES ('$name', '$provider', '$project', '$key_file');"
        ;;
      azure)
        if [ $# -lt 7 ]; then
          echo "Usage: $0 add <name> azure <subscription> <client_id> <client_secret> <tenant_id>"
          exit 1
        fi
        subscription="$4"
        client_id="$5"
        client_secret="$6"
        tenant_id="$7"
        sqlite3 "$DB" "INSERT OR REPLACE INTO accounts (name, provider, subscription, client_id, client_secret, tenant_id) VALUES ('$name', '$provider', '$subscription', '$client_id', '$client_secret', '$tenant_id');"
        ;;
      *)
        echo "Error: Unsupported provider '$provider'"
        echo "Supported providers: aws, gcp, azure"
        exit 1
        ;;
    esac
    
    echo "Added cloud account: $name ($provider)"
    ;;

  list)
    echo "Cloud Accounts:"
    echo "NAME              PROVIDER        REGION/PROJECT/SUBSCRIPTION"
    echo "------------------------------------------------------------"
    sqlite3 "$DB" "SELECT name, provider, COALESCE(region, project, subscription) FROM accounts ORDER BY name;" | while IFS='|' read -r name provider info; do
      printf "%-17s %-15s %s\n" "$name" "$provider" "$info"
    done
    ;;

  instances)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    
    if ! set_cloud_env "$name"; then
      exit 1
    fi
    
    echo "Instances for $name:"
    echo "=================================================================="
    
    case "$provider" in
      aws)
        aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType,PublicIpAddress]' --output table 2>/dev/null || echo "Failed to list AWS instances"
        ;;
      gcp)
        gcloud compute instances list --format="table(name,status,machine_type,networkInterfaces[0].accessConfigs[0].natIP)" 2>/dev/null || echo "Failed to list GCP instances"
        ;;
      azure)
        az vm list --query '[].{Name:name,Status:powerState,Size:hardwareProfile.vmSize,IP:publicIps}' --output table 2>/dev/null || echo "Failed to list Azure VMs"
        ;;
    esac
    ;;

  buckets)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    
    if ! set_cloud_env "$name"; then
      exit 1
    fi
    
    echo "Storage buckets for $name:"
    echo "=================================================================="
    
    case "$provider" in
      aws)
        aws s3 ls 2>/dev/null || echo "Failed to list S3 buckets"
        ;;
      gcp)
        gsutil ls 2>/dev/null || echo "Failed to list GCS buckets"
        ;;
      azure)
        az storage account list --query '[].{Name:name,Kind:kind}' --output table 2>/dev/null || echo "Failed to list Azure storage accounts"
        ;;
    esac
    ;;

  create-instance)
    if [ $# -lt 5 ]; then
      echo "Usage: $0 create-instance <name> <instance_type> <ami_id> <key_name>"
      exit 1
    fi
    name="$2"
    instance_type="$3"
    ami_id="$4"
    key_name="$5"
    
    if ! set_cloud_env "$name"; then
      exit 1
    fi
    
    if [ "$provider" != "aws" ]; then
      echo "Instance creation currently only supported for AWS"
      exit 1
    fi
    
    echo "Creating AWS EC2 instance..."
    aws ec2 run-instances --image-id "$ami_id" --count 1 --instance-type "$instance_type" --key-name "$key_name" --query 'Instances[0].InstanceId' --output text 2>/dev/null || echo "Failed to create instance"
    ;;

  delete)
    if [ $# -lt 2 ]; then
      usage
    fi
    name="$2"
    sqlite3 "$DB" "DELETE FROM accounts WHERE name='$name';"
    echo "Deleted cloud account: $name"
    ;;

  *)
    usage
    ;;
esac
