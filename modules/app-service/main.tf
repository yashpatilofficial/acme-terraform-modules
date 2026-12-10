locals {
  db_name    = replace(var.name, "-", "_")
  secret_id  = "acme/${var.env}/${var.name}"
  topics     = var.kafka == null ? {} : var.kafka.owned_topics
  all_topics = var.kafka == null ? [] : distinct(concat(keys(local.topics), var.kafka.consumed_topics))
}

# ---------- database ----------
resource "random_password" "db" {
  count   = var.database == null ? 0 : 1
  length  = 32
  special = false
}

resource "postgresql_role" "this" {
  count    = var.database == null ? 0 : 1
  name     = local.db_name
  login    = true
  password = random_password.db[0].result
}

resource "postgresql_database" "this" {
  count = var.database == null ? 0 : (var.database.shared_with == null ? 1 : 0)
  name  = local.db_name
  owner = postgresql_role.this[0].name
}

# A service reading another service's database gets connect + read-only, never ownership.
resource "postgresql_grant" "shared_connect" {
  count       = var.database != null && try(var.database.shared_with, null) != null ? 1 : 0
  database    = replace(var.database.shared_with, "-", "_")
  role        = postgresql_role.this[0].name
  object_type = "database"
  privileges  = ["CONNECT"]
}

locals {
  connect_db = var.database == null ? null : coalesce(try(replace(var.database.shared_with, "-", "_"), null), local.db_name)
  database_url = var.database == null ? null : format(
    "postgres://%s:%s@%s:%d/%s?sslmode=require",
    postgresql_role.this[0].name, random_password.db[0].result, var.database.host, var.database.port, local.connect_db,
  )
}

# ---------- kafka topics ----------
resource "kafka_topic" "owned" {
  for_each           = local.topics
  name               = each.key
  partitions         = each.value.partitions
  replication_factor = var.replication_factor
  config = {
    "retention.ms"   = tostring(each.value.retention_ms)
    "cleanup.policy" = each.value.cleanup_policy
  }
}

# ---------- secret consumed by External Secrets ----------
resource "aws_secretsmanager_secret" "this" {
  name                    = local.secret_id
  description             = "Runtime config for ${var.name} (${var.env}). Synced into Kubernetes by External Secrets."
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = 0
  tags                    = merge(var.tags, { service = var.name })
}

resource "aws_secretsmanager_secret_version" "this" {
  secret_id = aws_secretsmanager_secret.this.id
  secret_string = jsonencode(merge(
    var.extra_env,
    var.database == null ? {} : { DATABASE_URL = local.database_url },
    var.kafka == null ? {} : {
      KAFKA_BROKERS        = var.kafka.bootstrap_brokers
      KAFKA_CONSUMER_GROUP = coalesce(var.kafka.consumer_group, var.name)
    },
  ))
}

# ---------- workload IAM role (EKS Pod Identity) ----------
data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.env}-${var.name}"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = merge(var.tags, { service = var.name })
}

data "aws_iam_policy_document" "this" {
  statement {
    sid       = "ReadOwnSecret"
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
    resources = [aws_secretsmanager_secret.this.arn]
  }

  statement {
    sid       = "DecryptOwnSecret"
    actions   = ["kms:Decrypt"]
    resources = [var.kms_key_arn]
  }

  dynamic "statement" {
    for_each = try(var.kafka.cluster_arn, null) == null ? [] : [var.kafka.cluster_arn]
    content {
      sid       = "KafkaConnect"
      actions   = ["kafka-cluster:Connect", "kafka-cluster:DescribeCluster"]
      resources = [statement.value]
    }
  }

  dynamic "statement" {
    for_each = try(var.kafka.cluster_arn, null) == null || length(local.all_topics) == 0 ? [] : [var.kafka.cluster_arn]
    content {
      sid     = "KafkaTopics"
      actions = ["kafka-cluster:DescribeTopic", "kafka-cluster:ReadData", "kafka-cluster:WriteData"]
      resources = [
        for t in local.all_topics : "${replace(statement.value, ":cluster/", ":topic/")}/${t}"
      ]
    }
  }

  dynamic "statement" {
    for_each = try(var.kafka.cluster_arn, null) == null || length(try(var.kafka.consumed_topics, [])) == 0 ? [] : [var.kafka.cluster_arn]
    content {
      sid       = "KafkaConsumerGroup"
      actions   = ["kafka-cluster:AlterGroup", "kafka-cluster:DescribeGroup"]
      resources = ["${replace(statement.value, ":cluster/", ":group/")}/${coalesce(try(var.kafka.consumer_group, null), var.name)}"]
    }
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "runtime"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.this.json
}

resource "aws_eks_pod_identity_association" "this" {
  count           = var.eks_cluster_name == null ? 0 : 1
  cluster_name    = var.eks_cluster_name
  namespace       = var.namespace
  service_account = var.name
  role_arn        = aws_iam_role.this.arn
}
