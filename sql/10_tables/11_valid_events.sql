CREATE TABLE `dataguard-valid-events` (
  event_id STRING,
  table_id STRING,
  order_id STRING,
  customer_id STRING,
  amount DOUBLE,
  currency STRING,
  order_ts STRING,
  producer_version STRING
) WITH (
  'value.format' = 'json-registry'
);
