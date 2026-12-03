# DataGuard

Data-contract enforcement for Kafka streams on Confluent Cloud, with an AI-assisted incident agent.

Flink SQL validates `orders` events, quarantines bad records, computes a rolling 5-minute null rate for `customer_id`, and opens incidents. A Confluent Streaming Agent reads each incident, queries Lightning Tables through the Real-Time Context Engine MCP server, and writes a proposal-only recommendation. A human approves any action.

## What Terraform creates

| Component | Behavior |
|---|---|
| Environment (Stream Governance ESSENTIALS) | Created, or reused if `create_environment = false` |
| Kafka cluster (Basic) | Created, or reused if `create_kafka_cluster = false` |
| Schema Registry | Looked up (enabled with the environment) |
| Service accounts, role bindings, API keys | `dataguard-app-manager`, `dataguard-producer` |
| Flink compute pool | Created |
| `llm_textgen_model` | Created if `create_llm_textgen_model = true`; reused if `false` |
| Flink SQL (connections, tables, agent, pipeline, seed data) | Created from `sql/` as `confluent_flink_statement` |
| Kafka topics | Created by Flink `CREATE TABLE` (topic name = table name) |

Lightning Tables are enabled by `deploy.sh` through the Confluent CLI when installed. Otherwise enable them in the console.

## LLM model

The hackathon environment provides a Confluent-hosted model named `llm_textgen_model`. Keep the default:

```hcl
create_llm_textgen_model = false
```

Set it to `true` only if the model does not exist. Terraform then runs `CREATE MODEL IF NOT EXISTS llm_textgen_model` with `provider = 'confluent'` and `managed_model_name`. No external LLM API key is needed in either mode.

## Quick start

```bash
unzip dataguard-confluent-streaming-agent.zip
cd dataguard-confluent-streaming-agent
cp infra/terraform/terraform.tfvars.example infra/terraform/terraform.tfvars
# edit terraform.tfvars
./deploy.sh
```

`deploy.sh` runs init, validate and apply, enables Lightning Tables (if the CLI is available), and writes `.env` with producer credentials.

```bash
uv sync
uv run dataguard-produce                                  # healthy traffic
DATAFAULT_MODE=null_customer uv run dataguard-produce     # ~18% null customer_id
```

Flags: `./deploy.sh --plan`, `./deploy.sh --destroy`, `./deploy.sh --skip-lightning`.

## Prerequisites

- Terraform 1.5+, `uv`, Python 3.10+
- Confluent Cloud API key and secret (`confluent_cloud_api_key`, `confluent_cloud_api_secret`), created by you or your org admin
- The Real-Time Context Engine MCP endpoint
- Optional: Confluent CLI

## Layout

```text
deploy.sh
infra/terraform/   providers, environment, cluster, IAM, Flink pool, model, Flink statements
sql/               one statement per file, applied in stage order
src/dataguard/     producer
config/            contract reference
```

Stages: `00_connections` -> `10_tables` -> `20_agent` -> `30_pipeline`.

## Test the agent

```bash
set -a; source .env; set +a
uv sync
DATAFAULT_MODE=null_customer uv run dataguard-produce
```

Then in the Flink SQL workspace:

```sql
SHOW MODELS;     -- llm_textgen_model
SHOW AGENTS;     -- dataguard_incident_agent
SELECT * FROM `dataguard-active-incidents`;
SELECT * FROM `dataguard-agent-recommendations`;
```

## Caveats

- Streaming Agent SQL (`CREATE AGENT`, `CREATE TOOL`, `AI_RUN_AGENT`) and MCP options follow Confluent docs but were not run against a live account. If a statement fails, compare it with current docs.
- `terraform destroy` stops statements. Topics created by Flink DDL remain if you reuse an existing cluster.
- `EnvironmentAdmin` for the app-manager account is for hackathon speed; narrow it for production.
- Iceberg sink is not wired up. Add the Iceberg Sink connector on `dataguard-valid-events` next.
