CREATE TOOL IF NOT EXISTS `dataguard_rtce_context`
USING CONNECTION `dataguard_rtce_mcp_streamable`
COMMENT 'Discover Lightning Tables, inspect schemas, and run read-only queries through the Real-Time Context Engine.'
WITH (
  'type' = 'mcp',
  'allowed_tools' = 'listTopics,getMetadata,queryData'
);