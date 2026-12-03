CREATE TABLE `dataguard-current-quality-metrics` (
  table_id STRING,
  metric STRING,
  `value` DOUBLE,
  threshold DOUBLE,
  window_end TIMESTAMP_LTZ(3),
  PRIMARY KEY (table_id, metric) NOT ENFORCED
) WITH (
  'changelog.mode' = 'upsert',
  'kafka.cleanup-policy' = 'compact',
  'value.format' = 'json-registry'
);
