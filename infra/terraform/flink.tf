locals {
  sql_vars = {
    rtce_mcp_endpoint = local.rtce_mcp_endpoint
    cloud_api_key     = var.confluent_cloud_api_key
    cloud_api_secret  = var.confluent_cloud_api_secret
  }

  rtce_mcp_endpoint = var.rtce_mcp_endpoint != "" ? var.rtce_mcp_endpoint : format(
    "https://mcp.%s.%s.confluent.cloud/mcp/v1/context-engine/organizations/%s/environments/%s/kafka-clusters/%s",
    var.region,
    lower(var.cloud),
    data.confluent_organization.this.id,
    local.env_id,
    local.cluster_id
  )

  sql_root = "${path.module}/../../sql"

  stages = {
    connections  = "00_connections"
    tables       = "10_tables"
    agent_tools  = "20_agent_tools"
    agent        = "20_agent"
    agent_drop   = "21_agent_drop"
    tool_cleanup = "22_tool_cleanup"
    pipeline     = "30_pipeline"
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
  for_each       = var.deploy_agent_components ? local.stmt["connections"] : {}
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

resource "confluent_flink_statement" "agent_tools" {
  for_each       = var.deploy_agent_components ? local.stmt["agent_tools"] : {}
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

  depends_on = [
    confluent_flink_statement.connections,
    confluent_flink_statement.tables,
    confluent_flink_statement.tool_cleanup,
    confluent_rtce_topic.this
  ]
}

resource "confluent_flink_statement" "agent" {
  for_each       = var.deploy_agent_components ? local.stmt["agent"] : {}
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

  depends_on = [
    confluent_flink_statement.agent_drop,
    confluent_flink_statement.agent_tools,
    confluent_flink_statement.connections,
    confluent_flink_statement.tables,
    confluent_flink_statement.llm_textgen_model,
    confluent_rtce_topic.this
  ]
}

resource "confluent_flink_statement" "agent_drop" {
  for_each       = var.deploy_agent_components ? local.stmt["agent_drop"] : {}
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

  depends_on = [confluent_flink_statement.tables]
}

resource "confluent_flink_statement" "tool_cleanup" {
  for_each       = var.deploy_agent_components ? local.stmt["tool_cleanup"] : {}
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

  depends_on = [confluent_flink_statement.agent_drop]
}

resource "confluent_flink_statement" "pipeline" {
  for_each       = var.deploy_agent_components ? local.stmt["pipeline"] : {}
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
