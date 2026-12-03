CREATE TABLE `dataguard-table-contracts` (
  table_id STRING,
  owner_team STRING,
  on_call_channel STRING,
  max_null_rate_customer_id DOUBLE,
  freshness_sla_seconds INT,
  criticality STRING,
  downstream_dependencies STRING,
  PRIMARY KEY (table_id) NOT ENFORCED
) WITH (
  'changelog.mode' = 'upsert',
  'kafka.cleanup-policy' = 'compact',
  'value.format' = 'json-registry'
);
