output "ecr_repository_url" {
  description = "Адрес репозитория ECR — для docker push и для image в Kubernetes"
  value       = aws_ecr_repository.app.repository_url
}

output "github_actions_role_arn" {
  description = "ARN роли для aws-actions/configure-aws-credentials в ci.yml"
  value       = aws_iam_role.github_ecr_push.arn
}

output "aws_region" {
  value = var.region
}
