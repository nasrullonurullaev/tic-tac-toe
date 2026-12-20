# GitHub Actions получает ВРЕМЕННЫЙ доступ к AWS через OIDC — без ключей в секретах GitHub.

locals {
  github_owner     = split("/", var.github_repo)[0]
  github_repo_name = split("/", var.github_repo)[1]
}

# 1. AWS доверяет токенам, которые выдаёт GitHub Actions.
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# 2. КТО может взять роль: только указанная ветка указанного репозитория.
data "aws_iam_policy_document" "github_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Ключевое условие: без него роль мог бы взять ЛЮБОЙ репозиторий на GitHub.
    # GitHub присылает sub в формате с неизменяемыми ID владельца и репозитория:
    #   repo:owner@<owner_id>/name@<repo_id>:ref:refs/heads/main
    # ID не меняются при переименовании, поэтому чужой репозиторий с тем же
    # именем (после удаления/переименования твоего) роль взять не сможет.
    # Старый формат без ID оставлен на случай, если GitHub пришлёт его.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${local.github_owner}@${var.github_owner_id}/${local.github_repo_name}@${var.github_repo_id}:ref:refs/heads/${var.github_branch}",
        "repo:${var.github_repo}:ref:refs/heads/${var.github_branch}",
      ]
    }
  }
}

resource "aws_iam_role" "github_ecr_push" {
  name                 = "github-actions-ecr-push"
  description          = "GitHub Actions (${var.github_repo}@${var.github_branch}) pushes images to ECR"
  assume_role_policy   = data.aws_iam_policy_document.github_assume.json
  max_session_duration = 3600
}

# 3. ЧТО можно делать с ролью: только push в наш репозиторий ECR.
data "aws_iam_policy_document" "ecr_push" {
  statement {
    sid       = "EcrLogin"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"] # не привязывается к репозиторию, поэтому "*"
    resources = ["*"]
  }

  statement {
    sid    = "EcrPushTicTacToe"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchGetImage",
    ]
    resources = [aws_ecr_repository.app.arn]
  }
}

resource "aws_iam_role_policy" "github_ecr_push" {
  name   = "ecr-push-tic-tac-toe"
  role   = aws_iam_role.github_ecr_push.id
  policy = data.aws_iam_policy_document.ecr_push.json
}
