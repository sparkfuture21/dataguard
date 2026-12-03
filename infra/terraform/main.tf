data "confluent_organization" "this" {}

resource "confluent_environment" "this" {
  count        = var.create_environment ? 1 : 0
  display_name = var.environment_name

  stream_governance {
    package = "ESSENTIALS"
  }
}

locals {
  env_id = var.create_environment ? confluent_environment.this[0].id : var.confluent_environment_id
}

resource "confluent_kafka_cluster" "this" {
  count        = var.create_kafka_cluster ? 1 : 0
  display_name = var.kafka_cluster_name
  availability = "SINGLE_ZONE"
  cloud        = var.cloud
  region       = var.region

  standard {}

  environment {
    id = local.env_id
  }
}

locals {
  cluster_id = var.create_kafka_cluster ? confluent_kafka_cluster.this[0].id : var.kafka_cluster_id
}

data "confluent_environment" "this" {
  id         = local.env_id
  depends_on = [confluent_environment.this]
}

data "confluent_kafka_cluster" "this" {
  id = local.cluster_id

  environment {
    id = local.env_id
  }

  depends_on = [confluent_kafka_cluster.this]
}

data "confluent_schema_registry_cluster" "this" {
  environment {
    id = local.env_id
  }

  depends_on = [confluent_kafka_cluster.this, confluent_environment.this]
}

data "confluent_flink_region" "this" {
  cloud  = var.cloud
  region = var.region
}

resource "confluent_service_account" "app_manager" {
  display_name = "dataguard-app-manager"
  description  = "Runs DataGuard Flink statements"
}

resource "confluent_service_account" "producer" {
  display_name = "dataguard-producer"
  description  = "Produces order events"
}

resource "confluent_role_binding" "app_manager_admin" {
  principal   = "User:${confluent_service_account.app_manager.id}"
  role_name   = "EnvironmentAdmin"
  crn_pattern = data.confluent_environment.this.resource_name
}

resource "confluent_role_binding" "app_manager_assigner" {
  principal   = "User:${confluent_service_account.app_manager.id}"
  role_name   = "Assigner"
  crn_pattern = "${data.confluent_organization.this.resource_name}/service-account=${confluent_service_account.app_manager.id}"
}

resource "confluent_flink_compute_pool" "this" {
  display_name = "dataguard-pool"
  cloud        = var.cloud
  region       = var.region
  max_cfu      = var.flink_max_cfu

  environment {
    id = local.env_id
  }
}

resource "confluent_api_key" "flink" {
  display_name = "dataguard-flink-api-key"

  owner {
    id          = confluent_service_account.app_manager.id
    api_version = confluent_service_account.app_manager.api_version
    kind        = confluent_service_account.app_manager.kind
  }

  managed_resource {
    id          = data.confluent_flink_region.this.id
    api_version = data.confluent_flink_region.this.api_version
    kind        = data.confluent_flink_region.this.kind

    environment {
      id = local.env_id
    }
  }

  depends_on = [confluent_role_binding.app_manager_admin]
}

resource "confluent_api_key" "producer_kafka" {
  display_name = "dataguard-producer-kafka-key"

  disable_wait_for_ready = true

  owner {
    id          = confluent_service_account.producer.id
    api_version = confluent_service_account.producer.api_version
    kind        = confluent_service_account.producer.kind
  }

  managed_resource {
    id          = data.confluent_kafka_cluster.this.id
    api_version = data.confluent_kafka_cluster.this.api_version
    kind        = data.confluent_kafka_cluster.this.kind

    environment {
      id = local.env_id
    }
  }
}

resource "confluent_api_key" "producer_sr" {
  display_name = "dataguard-producer-sr-key"

  owner {
    id          = confluent_service_account.producer.id
    api_version = confluent_service_account.producer.api_version
    kind        = confluent_service_account.producer.kind
  }

  managed_resource {
    id          = data.confluent_schema_registry_cluster.this.id
    api_version = data.confluent_schema_registry_cluster.this.api_version
    kind        = data.confluent_schema_registry_cluster.this.kind

    environment {
      id = local.env_id
    }
  }
}

# Topic and subject are created by Flink DDL, so bind after the tables exist.
resource "confluent_role_binding" "producer_write" {
  principal   = "User:${confluent_service_account.producer.id}"
  role_name   = "DeveloperWrite"
  crn_pattern = "${data.confluent_kafka_cluster.this.rbac_crn}/kafka=${data.confluent_kafka_cluster.this.id}/topic=dataguard-raw-events"

  depends_on = [confluent_flink_statement.tables]
}

resource "confluent_role_binding" "producer_schema_read" {
  principal   = "User:${confluent_service_account.producer.id}"
  role_name   = "DeveloperRead"
  crn_pattern = "${data.confluent_schema_registry_cluster.this.resource_name}/subject=dataguard-raw-events-value"

  depends_on = [confluent_flink_statement.tables]
}
