data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "trust" {
  statement {
    sid    = "OnlyRepo"
    effect = "Allow"
    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]
    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
      ]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:Anderson18xd*/PulseTrack*:pull_request",
        "repo:Anderson18xd*/PulseTrack*:ref:refs/heads/main"
      ]
    }
  }
}

data "aws_iam_policy_document" "github_actions_permissions" {
  statement {
    sid    = "TerraformStateBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [
      "arn:aws:s3:::aws-bucket-ander-tfstate-11-2026"
    ]
  }

  statement {
    sid    = "TerraformStateObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      "arn:aws:s3:::aws-bucket-ander-tfstate-11-2026/pulsetrack/*"
    ]
  }

  statement {
    sid    = "PlanReadOnly"
    effect = "Allow"
    actions = [
      "ec2:Describe*",
      "iam:Get*",
      "iam:List*",
      "s3:Get*",
      "s3:List*",
      "elasticloadbalancing:Describe*",
      "ecr:Describe*",
      "ecr:Get*",
      "ecr:List*",
      "secretsmanager:DescribeSecret",
      "secretsmanager:GetResourcePolicy",
      "secretsmanager:GetSecretValue",
      "secretsmanager:List*",
      "ssm:GetParameter*",
      "ssm:Describe*",
      "ssm:List*",
      "logs:Describe*",
      "logs:List*",
      "ecs:Describe*",
      "ecs:List*",
      "kms:Describe*",
      "kms:Get*",
      "kms:List*",
      "application-autoscaling:Describe*",
      "application-autoscaling:ListTagsForResource",
      "cloudfront:GetDistribution",
      "cloudfront:GetDistributionConfig",
      "cloudfront:ListTagsForResource",
      "cloudfront:GetCachePolicy",
      "cloudfront:GetOriginRequestPolicy",
      "cloudfront:GetResponseHeadersPolicy",
      "cloudfront:GetOriginAccessControl"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "terraform-ci-permissions"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_permissions.json
}

resource "aws_iam_role" "github_actions" {
  name               = "actions-${var.project}-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}
