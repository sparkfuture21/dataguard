CREATE TOOL IF NOT EXISTS `dataguard_contract_context`
USING CONNECTION `dataguard_rtce_mcp`
WITH (
  'type' = 'mcp',
  'description' = 'Look up the data contract (owner, thresholds, downstream dependencies) for a table_id in the dataguard-table-contracts Lightning Table.'
);
