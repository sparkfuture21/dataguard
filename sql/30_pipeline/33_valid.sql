INSERT INTO `dataguard-valid-events`
SELECT event_id, table_id, order_id, customer_id, amount, currency, order_ts, producer_version
FROM `dataguard-raw-events`
WHERE customer_id IS NOT NULL;
