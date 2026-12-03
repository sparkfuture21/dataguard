INSERT INTO `dataguard-active-incidents`
SELECT
  CONCAT(table_id, '-', metric, '-', CAST(window_end AS STRING)),
  table_id,
  'NULL_RATE_BREACH',
  'customer_id',
  `value`,
  threshold,
  CASE WHEN `value` >= 0.10 THEN 'P1' ELSE 'P2' END,
  'OPEN',
  'payments-ingest',
  window_end
FROM `dataguard-current-quality-metrics`
WHERE metric = 'null_rate_customer_id' AND `value` > threshold;
