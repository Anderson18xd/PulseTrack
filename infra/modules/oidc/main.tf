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

#trivy:ignore:AVD-AWS-0345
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
    sid    = "TerraformPlanAndApplyInfra"
    effect = "Allow"
    actions = [
      "ec2:*",
      "elasticloadbalancing:*",
      "ecs:*",
      "ecr:*",
      "application-autoscaling:*",
      "dynamodb:*",
      "sqs:*",
      "lambda:*",
      "s3:*",
      "cloudfront:*",
      "logs:*",
      "cloudwatch:*", 
      "ssm:*",
      "secretsmanager:*",
      "kms:Describe*",
      "kms:Get*",
      "kms:List*",
      "sns:*" 
    ]
    resources = ["*"]
  }

  statement {
    sid    = "IAMForRolesAndPolicies"
    effect = "Allow"
    actions = [
      "iam:Get*",
      "iam:List*",
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:PutRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:PassRole"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "terraform-ci-permissions"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_permissions.json
}

#trivy:ignore:AVD-AWS-0345
resource "aws_iam_role" "github_actions" {
  name               = "actions-${var.project}-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}
