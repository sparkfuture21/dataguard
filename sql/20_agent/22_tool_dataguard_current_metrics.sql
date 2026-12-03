CREATE TOOL IF NOT EXISTS `dataguard_current_metrics`
USING CONNECTION `dataguard_rtce_mcp`
WITH (
  'type' = 'mcp',
  'description' = 'Look up current quality metrics for a table_id in the dataguard-current-quality-metrics Lightning Table.'
);
