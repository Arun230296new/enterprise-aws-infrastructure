data "aws_partition" "current" {}

locals {
  irsa_roles = {
    external_secrets = {
      namespace       = var.external_secrets_namespace
      service_account = var.external_secrets_service_account
    }
    load_balancer_controller = {
      namespace       = var.load_balancer_namespace
      service_account = var.load_balancer_service_account
    }
    fluent_bit = {
      namespace       = var.fluent_bit_namespace
      service_account = var.fluent_bit_service_account
    }
  }
}

resource "aws_iam_role" "irsa" {
  for_each = local.irsa_roles

  name = "${var.project_name}-${each.key}-irsa"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = var.oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${var.oidc_issuer_url}:aud" = "sts.amazonaws.com"
          "${var.oidc_issuer_url}:sub" = "system:serviceaccount:${each.value.namespace}:${each.value.service_account}"
        }
      }
    }]
  })

  tags = {
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

resource "aws_iam_policy" "external_secrets" {
  name        = "${var.project_name}-external-secrets-read"
  description = "Read project database secrets and decrypt through Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadProjectSecrets"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = var.secret_arn_prefix
      },
      {
        Sid    = "DecryptProjectSecrets"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey"
        ]
        Resource = var.secrets_kms_key_arn
        Condition = {
          StringEquals = {
            "kms:ViaService" = "secretsmanager.${var.aws_region}.${data.aws_partition.current.dns_suffix}"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "external_secrets" {
  role       = aws_iam_role.irsa["external_secrets"].name
  policy_arn = aws_iam_policy.external_secrets.arn
}

# Exact AWS-maintained policy for controller release v2.14.1.
resource "aws_iam_policy" "load_balancer_controller" {
  name        = "${var.project_name}-load-balancer-controller"
  description = "AWS Load Balancer Controller v2.14.1 official IAM policy"
  policy      = file("${path.module}/aws-load-balancer-controller-iam-policy.json")
}

resource "aws_iam_role_policy_attachment" "load_balancer_controller" {
  role       = aws_iam_role.irsa["load_balancer_controller"].name
  policy_arn = aws_iam_policy.load_balancer_controller.arn
}

resource "aws_iam_policy" "fluent_bit" {
  name        = "${var.project_name}-fluent-bit-cloudwatch"
  description = "Write application logs to the project CloudWatch log group"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DescribeLogGroups"
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      },
      {
        Sid    = "WriteApplicationLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${var.application_log_group_arn}:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "fluent_bit" {
  role       = aws_iam_role.irsa["fluent_bit"].name
  policy_arn = aws_iam_policy.fluent_bit.arn
}
