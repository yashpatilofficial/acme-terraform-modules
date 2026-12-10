# Exercises every module together against the Floci emulator (or a sandbox account).
terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    postgresql = {
      source  = "cyrilgdn/postgresql"
      version = "~> 1.25"
    }
    kafka = {
      source  = "Mongey/kafka"
      version = "~> 0.13"
    }
  }
}

variable "emulator" {
  description = "true when running against Floci."
  type        = bool
  default     = true
}

locals {
  name = "acme-example"
  tags = { project = "acme", env = "example", managed-by = "terraform" }
}

provider "aws" {
  region                      = "us-east-1"
  skip_credentials_validation = var.emulator
  skip_metadata_api_check     = var.emulator
  skip_requesting_account_id  = var.emulator
  s3_use_path_style           = var.emulator
  default_tags {
    tags = local.tags
  }
}

# On Floci the RDS proxy is published on localhost:7001 and the Kafka host listener on localhost:9300.
provider "postgresql" {
  host      = var.emulator ? "localhost" : module.rds.address
  port      = var.emulator ? 7001 : module.rds.port
  username  = "acme_admin"
  password  = jsondecode(data.aws_secretsmanager_secret_version.master.secret_string).password
  sslmode   = "require"
  superuser = false
}

provider "kafka" {
  bootstrap_servers = var.emulator ? ["localhost:9300"] : split(",", module.kafka.bootstrap_brokers)
  tls_enabled       = !var.emulator
  sasl_mechanism    = var.emulator ? null : "aws-iam"
  skip_tls_verify   = false
}

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "kms" {
  # In a key policy "*" refers to this key only, and root delegates to IAM: standard AWS default policy.
  #checkov:skip=CKV_AWS_111:key policy resource "*" is the key itself
  #checkov:skip=CKV_AWS_356:key policy resource "*" is the key itself
  #checkov:skip=CKV_AWS_109:key policy resource "*" is the key itself
  statement {
    sid       = "AccountAdmin"
    actions   = ["kms:*"]
    resources = ["*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

resource "aws_kms_key" "this" {
  description             = "${local.name} data key"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms.json
}

module "vpc" {
  source       = "../../modules/vpc"
  name         = local.name
  cidr_block   = "10.10.0.0/16"
  azs          = ["us-east-1a", "us-east-1b"]
  cluster_name = local.name
  tags         = local.tags
}

module "eks" {
  source      = "../../modules/eks"
  name        = local.name
  subnet_ids  = module.vpc.subnet_ids_by_tier["app"]
  kms_key_arn = aws_kms_key.this.arn
  tags        = local.tags
}

module "rds" {
  source              = "../../modules/rds-postgres"
  name                = local.name
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.subnet_ids_by_tier["data"]
  allowed_cidr_blocks = [module.vpc.vpc_cidr_block]
  kms_key_arn         = aws_kms_key.this.arn
  tags                = local.tags
}

data "aws_secretsmanager_secret_version" "master" {
  secret_id  = module.rds.master_secret_arn
  depends_on = [module.rds]
}

module "kafka" {
  source              = "../../modules/kafka"
  name                = local.name
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.subnet_ids_by_tier["data"]
  allowed_cidr_blocks = [module.vpc.vpc_cidr_block]
  tags                = local.tags
}

module "ecr" {
  source       = "../../modules/ecr"
  repositories = ["acme-example/app"]
  tags         = local.tags
}

module "ci_role" {
  source          = "../../modules/github-oidc-role"
  name            = "${local.name}-ci"
  create_provider = true
  subjects        = ["repo:example-owner/example-repo:ref:refs/heads/main"]
  tags            = merge(local.tags, { ecr-pull = "allowed" })
}

module "svc" {
  source    = "../../modules/app-service"
  name      = "example-svc"
  env       = "example"
  namespace = "example"
  database = {
    host = "floci"
    port = 7001
  }
  kafka = {
    bootstrap_brokers = module.kafka.bootstrap_brokers
    cluster_arn       = module.kafka.cluster_arn
    owned_topics      = { "example.events" = {} }
  }
  replication_factor = var.emulator ? 1 : 3
  kms_key_arn        = aws_kms_key.this.arn
  tags               = local.tags
}

output "secret_name" {
  value = module.svc.secret_name
}

output "topics" {
  value = module.svc.topics
}
