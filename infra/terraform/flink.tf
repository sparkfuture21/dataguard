locals {
  sql_vars = {
    rtce_mcp_endpoint = var.rtce_mcp_endpoint
    cloud_api_key     = var.confluent_cloud_api_key
  }

  sql_root = "${path.module}/../../sql"

  stages = {
    connections = "00_connections"
    tables      = "10_tables"
    agent       = "20_agent"
    pipeline    = "30_pipeline"
  }

  stmt = {
    for stage, dir in local.stages : stage => {
      for f in fileset("${local.sql_root}/${dir}", "*.sql") :
      f => templatefile("${local.sql_root}/${dir}/${f}", local.sql_vars)
    }
  }

  flink_props = {
    "sql.current-catalog"  = data.confluent_environment.this.display_name
    "sql.current-database" = data.confluent_kafka_cluster.this.display_name
  }
}

resource "confluent_flink_statement" "connections" {
  for_each       = local.stmt["connections"]
  statement_name = "dg-${replace(trimsuffix(each.key, ".sql"), "_", "-")}"
  statement      = each.value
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

  depends_on = [confluent_role_binding.app_manager_admin, confluent_role_binding.app_manager_assigner]
}

resource "confluent_flink_statement" "tables" {
  for_each       = local.stmt["tables"]
  statement_name = "dg-${replace(trimsuffix(each.key, ".sql"), "_", "-")}"
  statement      = each.value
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

resource "confluent_flink_statement" "agent" {
  for_each       = local.stmt["agent"]
  statement_name = "dg-${replace(trimsuffix(each.key, ".sql"), "_", "-")}"
  statement      = each.value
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

  depends_on = [confluent_flink_statement.tables, confluent_flink_statement.llm_textgen_model]
}

resource "confluent_flink_statement" "pipeline" {
  for_each       = local.stmt["pipeline"]
  statement_name = "dg-${replace(trimsuffix(each.key, ".sql"), "_", "-")}"
  statement      = each.value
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

  depends_on = [confluent_flink_statement.agent]
}
