# DataGuard

Data-contract enforcement for Kafka streams on Confluent Cloud, with an AI-assisted incident agent.

Flink SQL validates `orders` events, quarantines bad records, computes a five-minute tumbling null rate for `customer_id`, and opens incidents. Event time is parsed from the producer's `order_ts` field and uses a five-second watermark. A Confluent Streaming Agent reads each new incident, queries Lightning Tables through the Real-Time Context Engine MCP server, and writes a proposal-only recommendation. A human approves any action.

See [stream-lineage.md](stream-lineage.md) for the current Kafka, Flink, Lightning Tables, RTCE, and agent flow.

![DataGuard stream lineage](stream-lineage.png)

See [deployment-flow.md](deployment-flow.md) for the Terraform provisioning sequence and script modes.
Rendered image: [deployment-flow.png](deployment-flow.png).

## What Terraform creates

| Component | Behavior |
|---|---|
| Environment (Stream Governance ESSENTIALS) | Created, or reused if `create_environment = false` |
| Kafka cluster (Basic) | Created, or reused if `create_kafka_cluster = false` |
| Schema Registry | Looked up (enabled with the environment) |
| Service accounts, role bindings, API keys | `dataguard-app-manager`, `dataguard-producer` |
| Flink compute pool | Created |
| `llm_textgen_model` | Created if missing by default; set `create_llm_textgen_model = false` only when already provisioned |
| Flink SQL (connections, tables, agent, pipeline, seed data) | Created from `sql/` as `confluent_flink_statement` |
| Kafka topics | Created by Flink `CREATE TABLE` (topic name = table name) |
| Lightning Tables | Created by Terraform for all five DataGuard topics |

Lightning Tables are created by Terraform after their Kafka topics are ready.

## LLM model

Terraform creates a Confluent-hosted model named `llm_textgen_model` if it is missing. This also works when the model is already provisioned because the statement uses `IF NOT EXISTS`:

```hcl
create_llm_textgen_model = true
```

Set it to `false` only if the target environment already has this model. Terraform creates it with `provider = 'confluent'` and `managed_model_name`; no external LLM API key is needed.

## Quick start

```bash
unzip dataguard-confluent-streaming-agent.zip
cd dataguard-confluent-streaming-agent
cp infra/terraform/terraform.tfvars.example infra/terraform/terraform.tfvars
# edit terraform.tfvars
./deploy.sh
```

`deploy.sh` runs init, validate, and a complete Terraform apply, then writes `.env` with producer credentials. It does not require the Confluent CLI.

The apply creates the base topics, enables their Lightning Tables, and then creates the MCP connection, agent, and pipeline in dependency order. Terraform prints the generated RTCE endpoint and exposes it as `terraform output -raw rtce_mcp_endpoint`. `./deploy.sh --skip-lightning` is available for a base-only deployment; it defers Lightning Tables and dependent agent components.

The metric uses a five-minute tumbling window, not a continuously rolling window. Results are emitted after the window closes and its watermark passes the end time.

```bash
uv sync
uv run dataguard-produce                                  # healthy traffic
DATAFAULT_MODE=null_customer uv run dataguard-produce     # ~18% null customer_id
```

Flags: `./deploy.sh --plan`, `./deploy.sh --destroy`, `./deploy.sh --skip-lightning`.

## Prerequisites

- Terraform 1.5+, `uv`, Python 3.10+
- Confluent Cloud API key and secret (`confluent_cloud_api_key`, `confluent_cloud_api_secret`), created by you or your org admin
- The Real-Time Context Engine MCP endpoint is derived from the Terraform-managed organization, environment, and Kafka cluster. An override is optional.

## Layout

```text
deploy.sh
infra/terraform/   providers, environment, cluster, IAM, Flink pool, model, Flink statements
sql/               one statement per file, applied in stage order
src/dataguard/     producer
config/            contract reference
```

Terraform orders the SQL and resources as follows: MCP connection and core tables; Lightning Tables; legacy-agent/tool cleanup and RTCE tool creation; agent creation; then seed data and streaming pipeline statements. The source SQL is grouped under `00_connections/`, `10_tables/`, `20_agent_tools/`, `20_agent/`, `21_agent_drop/`, `22_tool_cleanup/`, and `30_pipeline/`.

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

- Streaming Agent and RTCE MCP availability depends on the Confluent account, region, and preview-feature access. The current agent produces recommendations only; automated remediation is not configured.
- `terraform destroy` stops statements. Topics created by Flink DDL remain if you reuse an existing cluster.
- `EnvironmentAdmin` for the app-manager account is for hackathon speed; narrow it for production.
- Iceberg sink is not wired up. Add the Iceberg Sink connector on `dataguard-valid-events` next.

#latest