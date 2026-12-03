#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF="$ROOT/infra/terraform"
MODE="apply"; DEPLOY_AGENT_COMPONENTS=true; DEPLOY_LIGHTNING_TABLES=true

for a in "$@"; do
  case "$a" in
    --plan) MODE="plan" ;;
    --destroy) MODE="destroy" ;;
    --skip-lightning) DEPLOY_AGENT_COMPONENTS=false; DEPLOY_LIGHTNING_TABLES=false ;;
    -h|--help) echo "Usage: ./deploy.sh [--plan|--destroy] [--skip-lightning]"; exit 0 ;;
    *) echo "Unknown option: $a"; exit 1 ;;
  esac
done

command -v terraform >/dev/null || { echo "terraform is required"; exit 1; }

if [ ! -f "$TF/terraform.tfvars" ]; then
  cp "$TF/terraform.tfvars.example" "$TF/terraform.tfvars"
  echo "Created $TF/terraform.tfvars. Fill it in and rerun ./deploy.sh"
  exit 1
fi

cd "$TF"
terraform init -input=false
terraform validate

case "$MODE" in
  plan)
    terraform plan -input=false \
      -var="deploy_agent_components=$DEPLOY_AGENT_COMPONENTS" \
      -var="deploy_lightning_tables=$DEPLOY_LIGHTNING_TABLES"
    exit 0
    ;;
  destroy) terraform destroy -auto-approve -input=false; rm -f "$ROOT/.env"; exit 0 ;;
esac

terraform apply -auto-approve -input=false \
  -var="deploy_agent_components=$DEPLOY_AGENT_COMPONENTS" \
  -var="deploy_lightning_tables=$DEPLOY_LIGHTNING_TABLES"

out() { terraform output -raw "$1"; }

cat > "$ROOT/.env" <<EOF
CONFLUENT_BOOTSTRAP_SERVERS=$(out bootstrap_servers)
CONFLUENT_API_KEY=$(out producer_kafka_api_key)
CONFLUENT_API_SECRET=$(out producer_kafka_api_secret)
CONFLUENT_SCHEMA_REGISTRY_URL=$(out schema_registry_url)
CONFLUENT_SCHEMA_REGISTRY_API_KEY=$(out producer_sr_api_key)
CONFLUENT_SCHEMA_REGISTRY_API_SECRET=$(out producer_sr_api_secret)
EOF
chmod 600 "$ROOT/.env"
echo "Wrote $ROOT/.env"
echo "RTCE MCP endpoint: $(out rtce_mcp_endpoint)"

cat <<EOF

Deployed. Next:
  uv sync
  uv run dataguard-produce
  DATAFAULT_MODE=null_customer uv run dataguard-produce
EOF
