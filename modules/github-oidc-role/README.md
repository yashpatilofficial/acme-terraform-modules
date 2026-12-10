<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_openid_connect_provider.github](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider) | resource |
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.inline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_policy_document.assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_create_provider"></a> [create\_provider](#input\_create\_provider) | Create the GitHub OIDC identity provider (once per account). | `bool` | `false` | no |
| <a name="input_inline_policy_json"></a> [inline\_policy\_json](#input\_inline\_policy\_json) | Optional inline policy document. | `string` | `null` | no |
| <a name="input_max_session_duration"></a> [max\_session\_duration](#input\_max\_session\_duration) | Session length in seconds. | `number` | `3600` | no |
| <a name="input_name"></a> [name](#input\_name) | Role name. | `string` | n/a | yes |
| <a name="input_policy_arns"></a> [policy\_arns](#input\_policy\_arns) | Managed policies to attach. | `list(string)` | `[]` | no |
| <a name="input_provider_arn"></a> [provider\_arn](#input\_provider\_arn) | Existing GitHub OIDC provider ARN, used when create\_provider is false. | `string` | `null` | no |
| <a name="input_subjects"></a> [subjects](#input\_subjects) | Allowed token subjects, e.g. repo:owner/repo:ref:refs/heads/main or repo:owner/repo:environment:aws-dev. | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags added to the role (also usable as principal tags for ABAC). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_provider_arn"></a> [provider\_arn](#output\_provider\_arn) | GitHub OIDC provider ARN. |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | Role ARN to put in the workflow's role-to-assume. |
<!-- END_TF_DOCS -->