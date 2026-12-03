variable "confluent_cloud_api_key" {
  type      = string
  sensitive = true
}

variable "confluent_cloud_api_secret" {
  type      = string
  sensitive = true
}

variable "create_environment" {
  type    = bool
  default = true
}

variable "environment_name" {
  type    = string
  default = "dataguard"
}

variable "confluent_environment_id" {
  type        = string
  default     = ""
  description = "Required when create_environment = false"
}

variable "create_kafka_cluster" {
  type    = bool
  default = true
}

variable "kafka_cluster_name" {
  type    = string
  default = "dataguard"
}

variable "kafka_cluster_id" {
  type        = string
  default     = ""
  description = "Required when create_kafka_cluster = false"
}

variable "cloud" {
  type    = string
  default = "AWS"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "flink_max_cfu" {
  type    = number
  default = 10
}

variable "create_llm_textgen_model" {
  type        = bool
  default     = true
  description = "Create llm_textgen_model if it does not already exist. Set false only when the target environment already has the model."
}

variable "managed_model_name" {
  type        = string
  default     = "anthropic.claude-sonnet-4-6"
  description = "Confluent managed model identifier. Used only when create_llm_textgen_model = true."
}

variable "deploy_agent_components" {
  type        = bool
  default     = true
  description = "Create the MCP connection, agent, and pipeline statements after Lightning Tables are ready."
}

variable "deploy_lightning_tables" {
  type        = bool
  default     = true
  description = "Create Lightning Tables for the DataGuard Kafka topics."
}

variable "rtce_mcp_endpoint" {
  type        = string
  default     = ""
  description = "Optional RTCE MCP endpoint override. Defaults to the endpoint for the managed organization, environment, and Kafka cluster."
}
