variable "name" {
  description = "Service name, e.g. acme-api. Used for the database, role, secret and IAM role."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,30}$", var.name))
    error_message = "name must be lowercase letters, digits and dashes, 3-31 chars."
  }
}

variable "env" {
  description = "Environment name, e.g. dev."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace the service runs in."
  type        = string
}

variable "database" {
  description = "Create a dedicated database and login role. Null for services without a database."
  type = object({
    host        = string # host the workload connects to
    port        = number
    owns_schema = optional(bool, true)
    shared_with = optional(string) # name of another service's database to connect to instead
  })
  default = null
}

variable "kafka" {
  description = "Kafka access: bootstrap string, topics this service owns (created here) and topics it consumes."
  type = object({
    bootstrap_brokers = string
    cluster_arn       = optional(string)
    owned_topics = optional(map(object({
      partitions     = optional(number, 3)
      retention_ms   = optional(number, 604800000)
      cleanup_policy = optional(string, "delete")
    })), {})
    consumed_topics = optional(list(string), [])
    consumer_group  = optional(string)
  })
  default = null
}

variable "replication_factor" {
  description = "Replication factor for owned topics. 1 on single-broker emulators, 3 on MSK."
  type        = number
  default     = 3
}

variable "kms_key_arn" {
  description = "KMS key for the service secret."
  type        = string
}

variable "eks_cluster_name" {
  description = "Cluster for the EKS Pod Identity association. Null skips the association (local clusters)."
  type        = string
  default     = null
}

variable "extra_env" {
  description = "Extra non-sensitive config merged into the service secret."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}
