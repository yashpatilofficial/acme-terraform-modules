<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0 |
| <a name="requirement_kafka"></a> [kafka](#requirement\_kafka) | >= 0.10, < 1.0 |
| <a name="requirement_postgresql"></a> [postgresql](#requirement\_postgresql) | >= 1.25, < 2.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.6, < 4.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |
| <a name="provider_kafka"></a> [kafka](#provider\_kafka) | 0.13.2 |
| <a name="provider_postgresql"></a> [postgresql](#provider\_postgresql) | 1.27.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.9.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_eks_pod_identity_association.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_pod_identity_association) | resource |
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_secretsmanager_secret.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [kafka_topic.owned](https://registry.terraform.io/providers/Mongey/kafka/latest/docs/resources/topic) | resource |
| [postgresql_database.this](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/database) | resource |
| [postgresql_grant.shared_connect](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/grant) | resource |
| [postgresql_role.this](https://registry.terraform.io/providers/cyrilgdn/postgresql/latest/docs/resources/role) | resource |
| [random_password.db](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [aws_iam_policy_document.assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_database"></a> [database](#input\_database) | Create a dedicated database and login role. Null for services without a database. | <pre>object({<br/>    host        = string # host the workload connects to<br/>    port        = number<br/>    owns_schema = optional(bool, true)<br/>    shared_with = optional(string) # name of another service's database to connect to instead<br/>  })</pre> | `null` | no |
| <a name="input_eks_cluster_name"></a> [eks\_cluster\_name](#input\_eks\_cluster\_name) | Cluster for the EKS Pod Identity association. Null skips the association (local clusters). | `string` | `null` | no |
| <a name="input_env"></a> [env](#input\_env) | Environment name, e.g. dev. | `string` | n/a | yes |
| <a name="input_extra_env"></a> [extra\_env](#input\_extra\_env) | Extra non-sensitive config merged into the service secret. | `map(string)` | `{}` | no |
| <a name="input_kafka"></a> [kafka](#input\_kafka) | Kafka access: bootstrap string, topics this service owns (created here) and topics it consumes. | <pre>object({<br/>    bootstrap_brokers = string<br/>    cluster_arn       = optional(string)<br/>    owned_topics = optional(map(object({<br/>      partitions     = optional(number, 3)<br/>      retention_ms   = optional(number, 604800000)<br/>      cleanup_policy = optional(string, "delete")<br/>    })), {})<br/>    consumed_topics = optional(list(string), [])<br/>    consumer_group  = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | KMS key for the service secret. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Service name, e.g. acme-api. Used for the database, role, secret and IAM role. | `string` | n/a | yes |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | Kubernetes namespace the service runs in. | `string` | n/a | yes |
| <a name="input_replication_factor"></a> [replication\_factor](#input\_replication\_factor) | Replication factor for owned topics. 1 on single-broker emulators, 3 on MSK. | `number` | `3` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags added to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_name"></a> [database\_name](#output\_database\_name) | Database the service connects to. |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | Workload IAM role. |
| <a name="output_secret_name"></a> [secret\_name](#output\_secret\_name) | Secrets Manager name the ExternalSecret reads (acme/<env>/<service>). |
| <a name="output_topics"></a> [topics](#output\_topics) | Topics created for this service. |
<!-- END_TF_DOCS -->