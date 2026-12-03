# Creates llm_textgen_model only when create_llm_textgen_model = true.
# When false, the agent reuses the model pre-provisioned by the Confluent hackathon environment.
resource "confluent_flink_statement" "llm_textgen_model" {
  count = var.create_llm_textgen_model ? 1 : 0

  statement_name = "dg-create-llm-textgen-model"
  statement      = <<-EOT
    CREATE MODEL IF NOT EXISTS `llm_textgen_model`
    INPUT (message STRING)
    OUTPUT (response STRING)
    WITH (
      'provider' = 'confluent',
      'task' = 'text_generation',
      'confluent.model' = '${var.managed_model_name}',
      'confluent.system_prompt' = 'You are a data-quality incident responder. Use the available tools, state evidence, identify likely root cause, and propose only safe, approval-gated remediation actions.'
    );
  EOT
  properties     = local.flink_props
  stopped        = false

  organization {
    id = data.confluent_organization.this.id
  }

  environment {
    id = local.env_id
  }

  compute_pool {
    id = confluent_flink_compute_pool.this.id
  }

  principal {
    id = confluent_service_account.app_manager.id
  }

  rest_endpoint = data.confluent_flink_region.this.rest_endpoint

  credentials {
    key    = confluent_api_key.flink.id
    secret = confluent_api_key.flink.secret
  }

  depends_on = [confluent_flink_statement.connections]
}
