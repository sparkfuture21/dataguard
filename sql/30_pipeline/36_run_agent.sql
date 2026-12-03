INSERT INTO `dataguard-agent-recommendations`
SELECT incident_id, response
FROM `dataguard-active-incidents`,
LATERAL TABLE(AI_RUN_AGENT(
  `dataguard_incident_agent`,
  CONCAT('Investigate DataGuard incident ', incident_id,
         ' for table ', table_id,
         '. Violation: ', violation,
         ' on field ', field,
         '. Observed rate: ', CAST(observed_null_rate AS STRING),
         '. Threshold: ', CAST(threshold AS STRING),
         '. Recommend a safe, approval-gated remediation.')
))
WHERE status = 'OPEN';
