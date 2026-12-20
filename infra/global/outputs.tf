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

output "route53_zone_id" {
  value = data.aws_route53_zone.main.zone_id
}

output "acm_certificate_arn" {
  description = "Сертификат *.домен; ALB находит его сам по host в Ingress"
  value       = aws_acm_certificate_validation.main.certificate_arn
}
