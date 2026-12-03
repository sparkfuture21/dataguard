INSERT INTO `dataguard-quarantine-events`
SELECT event_id, table_id, order_id, customer_id, amount, currency, order_ts, producer_version,
       'NULL_REQUIRED_FIELD', 'customer_id'
FROM `dataguard-raw-events`
WHERE customer_id IS NULL;
