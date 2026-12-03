CREATE CONNECTION IF NOT EXISTS `dataguard_rtce_mcp`
WITH (
  'type' = 'mcp_server',
  'endpoint' = '${rtce_mcp_endpoint}',
  'api-key' = '${cloud_api_key}'
);
