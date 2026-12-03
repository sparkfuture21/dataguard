CREATE CONNECTION IF NOT EXISTS `dataguard_rtce_mcp_streamable`
WITH (
  'type' = 'mcp_server',
  'endpoint' = '${rtce_mcp_endpoint}',
  'username' = '${cloud_api_key}',
  'password' = '${cloud_api_secret}',
  'transport-type' = 'STREAMABLE_HTTP'
);
