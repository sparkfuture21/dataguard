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
  default     = false
  description = "Create a new Confluent managed model named llm_textgen_model. Set false to reuse the hackathon-provided model."
}

variable "managed_model_name" {
  type        = string
  default     = "anthropic.claude-sonnet-4-6"
  description = "Confluent managed model identifier. Used only when create_llm_textgen_model = true."
}

variable "rtce_mcp_endpoint" {
  type = string
}
