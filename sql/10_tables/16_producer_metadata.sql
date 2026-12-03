CREATE TABLE `dataguard-producer-metadata` (
  table_id STRING,
  service STRING,
  owner_team STRING,
  last_deployment_version STRING,
  last_deployment_note STRING,
  PRIMARY KEY (table_id) NOT ENFORCED
) WITH (
  'changelog.mode' = 'upsert',
  'kafka.cleanup-policy' = 'compact',
  'value.format' = 'json-registry'
);
