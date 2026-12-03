CREATE TABLE `dataguard-agent-recommendations` (
  incident_id STRING,
  recommendation STRING,
  PRIMARY KEY (incident_id) NOT ENFORCED
) WITH (
  'changelog.mode' = 'upsert',
  'kafka.cleanup-policy' = 'compact',
  'value.format' = 'json-registry'
);
