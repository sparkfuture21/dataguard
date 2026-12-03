INSERT INTO `dataguard-agent-recommendations`
WITH new_incidents AS (
  SELECT *
  FROM TO_CHANGELOG(
    input => TABLE `dataguard-active-incidents` PARTITION BY incident_id,
    op_mapping => MAP['INSERT', 'INSERT']
  )
)
SELECT i.incident_id, agent_result.response
FROM new_incidents AS i,
LATERAL TABLE(AI_RUN_AGENT(
  `dataguard_incident_agent`,
  CONCAT('Investigate DataGuard incident ', i.incident_id,
         ' for table ', i.table_id,
         '. Violation: ', i.violation,
         ' on field ', i.field,
         '. Observed rate: ', CAST(i.observed_null_rate AS STRING),
         '. Threshold: ', CAST(i.threshold AS STRING),
         '. Recommend a safe, approval-gated remediation.'),
  i.incident_id
)) AS agent_result(agent_status, response)
WHERE i.status = 'OPEN';
