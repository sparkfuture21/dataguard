CREATE TOOL IF NOT EXISTS `dataguard_open_incidents`
USING CONNECTION `dataguard_rtce_mcp`
WITH (
  'type' = 'mcp',
  'description' = 'Look up open incidents for a table_id in the dataguard-active-incidents Lightning Table.'
);
