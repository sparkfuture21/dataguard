# DataGuard Deployment Flow

```mermaid
flowchart TD
    start["./deploy.sh"] --> vars{"terraform.tfvars exists?"}
    vars -->|No| copy["Copy terraform.tfvars.example<br/>Fill in API credentials"]
    copy --> stop["Exit; rerun after configuration"]
    vars -->|Yes| init["terraform init"]
    init --> validate["terraform validate"]
    validate --> mode{"Script mode"}

    mode -->|--plan| plan["terraform plan<br/>No resources changed"]
    mode -->|--destroy| destroy["terraform destroy<br/>Remove .env"]
    mode -->|Default apply| apply["terraform apply"]

    subgraph foundation["Confluent foundation"]
        env["Environment and Kafka cluster"]
        accounts["Service accounts, RBAC,<br/>API keys, Schema Registry"]
        flink["Flink compute pool"]
        env --> accounts
        env --> flink
    end

    apply --> foundation
    foundation --> connection["RTCE MCP connection"]
    connection --> model["Managed text-generation model<br/>(if missing)"]
    connection --> tables["Flink core tables<br/>Create Kafka topics and schemas"]
    tables --> lightning["Five Lightning Tables<br/>confluent_rtce_topic"]

    tables --> agentDrop["Drop existing agent<br/>and legacy tools"]
    agentDrop --> cleanup["Remove legacy tool registrations"]
    cleanup --> tool["Create RTCE MCP tool"]
    lightning --> tool
    connection --> tool
    tool --> agent["Create Streaming Agent"]
    model --> agent
    agentDrop --> agent
    agent --> pipeline["Seed context and start<br/>validation, metrics, incidents,<br/>and AI_RUN_AGENT statements"]

    pipeline --> outputs["Write .env and print<br/>RTCE MCP endpoint"]
    outputs --> app["uv sync<br/>uv run dataguard-produce"]

    skip["--skip-lightning"] -. "Disable Lightning Tables<br/>and agent components" .-> apply

    classDef command fill:#34495e,color:#fff,stroke:#273746;
    classDef resource fill:#176b87,color:#fff,stroke:#104e64;
    classDef agent fill:#34845a,color:#fff,stroke:#256342;
    classDef output fill:#8e5a24,color:#fff,stroke:#70471d;
    class start,init,validate,apply,plan,destroy,copy,stop,skip command;
    class env,accounts,flink,connection,model,tables,lightning,agentDrop,cleanup,tool resource;
    class agent,pipeline agent;
    class outputs,app output;
```

The default `./deploy.sh` path provisions the full stack without the Confluent CLI. `--skip-lightning` is for a base-only apply; `--destroy` removes the Terraform-managed infrastructure and generated `.env` file.