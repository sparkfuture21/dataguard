CREATE TOOL IF NOT EXISTS `dataguard_producer_info`
USING CONNECTION `dataguard_rtce_mcp`
WITH (
  'type' = 'mcp',
  'description' = 'Look up the producer service, owner and last deployment for a table_id in the dataguard-producer-metadata Lightning Table.'
);
