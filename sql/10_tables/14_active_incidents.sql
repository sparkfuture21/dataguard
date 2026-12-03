CREATE TABLE `dataguard-active-incidents` (
  incident_id STRING,
  table_id STRING,
  violation STRING,
  field STRING,
  observed_null_rate DOUBLE,
  threshold DOUBLE,
  severity STRING,
  status STRING,
  owner_team STRING,
  detected_at TIMESTAMP_LTZ(3),
  PRIMARY KEY (incident_id) NOT ENFORCED
) WITH (
  'changelog.mode' = 'upsert',
  'kafka.cleanup-policy' = 'compact',
  'value.format' = 'json-registry'
);
