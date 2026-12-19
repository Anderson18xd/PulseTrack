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
        "repo:Anderson18xd@189569606/Improving_skills@1484041451:ref:refs/heads/main",
        "repo:Anderson18xd@189569606/Improving_skills@1484041451:pull_request"
      ]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "github-actions-${var.project}-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}
