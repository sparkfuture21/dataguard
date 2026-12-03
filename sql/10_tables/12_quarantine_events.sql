CREATE TABLE `dataguard-quarantine-events` (
  event_id STRING,
  table_id STRING,
  order_id STRING,
  customer_id STRING,
  amount DOUBLE,
  currency STRING,
  order_ts STRING,
  producer_version STRING,
  violation STRING,
  violation_field STRING
) WITH (
  'value.format' = 'json-registry'
);
