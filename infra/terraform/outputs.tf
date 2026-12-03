output "environment_id" {
  value = local.env_id
}

output "cluster_id" {
  value = local.cluster_id
}

output "cloud" {
  value = var.cloud
}

output "region" {
  value = var.region
}

output "rtce_mcp_endpoint" {
  value = local.rtce_mcp_endpoint
}

output "bootstrap_servers" {
  value = replace(data.confluent_kafka_cluster.this.bootstrap_endpoint, "SASL_SSL://", "")
}

output "schema_registry_url" {
  value = data.confluent_schema_registry_cluster.this.rest_endpoint
}

output "producer_kafka_api_key" {
  value     = confluent_api_key.producer_kafka.id
  sensitive = true
}

output "producer_kafka_api_secret" {
  value     = confluent_api_key.producer_kafka.secret
  sensitive = true
}

output "producer_sr_api_key" {
  value     = confluent_api_key.producer_sr.id
  sensitive = true
}

output "producer_sr_api_secret" {
  value     = confluent_api_key.producer_sr.secret
  sensitive = true
}

output "llm_textgen_model_created" {
  value = var.create_llm_textgen_model
}
