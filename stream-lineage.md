# DataGuard Stream Lineage

```mermaid
flowchart LR
    producer["dataguard-produce<br/>Python producer"] --> raw["Kafka topic<br/>dataguard-raw-events"]

    raw -->|customer_id present| valid["Kafka topic<br/>dataguard-valid-events"]
    raw -->|customer_id is null| quarantine["Kafka topic<br/>dataguard-quarantine-events"]
    raw -->|order_time; 5s watermark<br/>5-minute TUMBLE| metrics["Kafka topic<br/>dataguard-current-quality-metrics"]
    metrics -->|null rate exceeds threshold| incidents["Kafka topic<br/>dataguard-active-incidents"]

    contractSeed["Seed contract"] --> contracts["Kafka topic<br/>dataguard-table-contracts"]
    producerSeed["Seed producer metadata"] --> producerMetadata["Kafka topic<br/>dataguard-producer-metadata"]

    contracts --> contractsLT["Lightning Table<br/>dataguard-table-contracts"]
    producerMetadata --> producerMetadataLT["Lightning Table<br/>dataguard-producer-metadata"]
    metrics --> metricsLT["Lightning Table<br/>dataguard-current-quality-metrics"]
    incidents --> incidentsLT["Lightning Table<br/>dataguard-active-incidents"]

    incidents -->|new incident| agent["Flink AI_RUN_AGENT<br/>dataguard_incident_agent"]
    contractsLT -. "MCP tools" .-> rtce["Real-Time Context Engine<br/>MCP"]
    producerMetadataLT -. "MCP tools" .-> rtce
    metricsLT -. "MCP tools" .-> rtce
    incidentsLT -. "MCP tools" .-> rtce
    rtce -. "context responses" .-> agent

    agent -->|proposal only| recommendations["Kafka topic<br/>dataguard-agent-recommendations"]
    recommendations --> recommendationsLT["Lightning Table<br/>dataguard-agent-recommendations"]
    recommendationsLT --> approval["Human reviews recommendation"]

    classDef kafka fill:#1f5f91,color:#fff,stroke:#16466b;
    classDef flink fill:#27855b,color:#fff,stroke:#1d6544;
    classDef lightning fill:#126d70,color:#fff,stroke:#0e5557;
    classDef mcp fill:#6b4c91,color:#fff,stroke:#50396d;
    class raw,valid,quarantine,metrics,incidents,contracts,producerMetadata,recommendations kafka;
    class agent flink;
    class contractsLT,producerMetadataLT,metricsLT,incidentsLT,recommendationsLT lightning;
    class rtce mcp;
```

`dataguard-valid-events` is not currently connected to an Iceberg sink. The agent produces recommendations only; Slack/Jira delivery and automated remediation are not configured.