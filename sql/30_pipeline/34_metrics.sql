INSERT INTO `dataguard-current-quality-metrics`
SELECT
  table_id,
  'null_rate_customer_id',
  CAST(SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS DOUBLE) / COUNT(*),
  0.01,
  window_end
FROM TABLE(TUMBLE(TABLE `dataguard-raw-events`, DESCRIPTOR(order_time), INTERVAL '5' MINUTE))
GROUP BY table_id, window_start, window_end;
