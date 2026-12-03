CREATE TABLE `dataguard-raw-events` (
  event_id STRING,
  table_id STRING,
  order_id STRING,
  customer_id STRING,
  amount DOUBLE,
  currency STRING,
  order_ts STRING,
  producer_version STRING,
  order_time AS TO_TIMESTAMP_LTZ(order_ts, 'yyyy-MM-dd''T''HH:mm:ss.SSSXXX'),
  WATERMARK FOR order_time AS order_time - INTERVAL '5' SECOND
) WITH (
  'value.format' = 'json-registry'
);
