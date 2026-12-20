# Зону Route 53 AWS создал сам при покупке домена, поэтому Terraform её
# не создаёт, а только читает (data). Удалять её destroy'ем нельзя:
# новая зона получила бы другие NS, и домен перестал бы работать.
data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

# Сертификат для HTTPS. Живёт здесь, а не в infra/eks: выпуск занимает
# минуты, а кластер мы пересоздаём. ACM бесплатен для ALB.
# Wildcard покрывает tic-tac-toe.<домен>, argocd.<домен> и любые другие.
resource "aws_acm_certificate" "main" {
  domain_name               = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# ACM проверяет, что домен наш: просит положить CNAME-запись в зону.
# Ключ — имя домена: оно известно ещё до создания сертификата.
# Для домена и *.домена ACM просит одну и ту же запись; allow_overwrite
# разрешает обоим ресурсам записать её без ошибки.
resource "aws_route53_record" "acm_validation" {
  for_each = {
    for o in aws_acm_certificate.main.domain_validation_options : o.domain_name => {
      name   = o.resource_record_name
      type   = o.resource_record_type
      record = o.resource_record_value
    }
  }

  zone_id         = data.aws_route53_zone.main.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 300
  allow_overwrite = true
}

# Ждёт, пока ACM увидит записи и выпустит сертификат (обычно 1–5 минут).
resource "aws_acm_certificate_validation" "main" {
  certificate_arn         = aws_acm_certificate.main.arn
  validation_record_fqdns = [for r in aws_route53_record.acm_validation : r.fqdn]
}
