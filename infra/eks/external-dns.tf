# ExternalDNS: видит host в Ingress (tic-tac-toe.<домен>) и сам создаёт
# в Route 53 запись, указывающую на ALB. Руками DNS не трогаем.

data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

module "external_dns_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "~> 2.12"

  name = "external-dns"

  # Права только на нашу зону, а не на весь Route 53.
  attach_external_dns_policy    = true
  external_dns_hosted_zone_arns = [data.aws_route53_zone.main.arn]

  associations = {
    this = {
      cluster_name    = module.eks.cluster_name
      namespace       = "kube-system"
      service_account = "external-dns"
    }
  }
}

resource "helm_release" "external_dns" {
  name       = "external-dns"
  namespace  = "kube-system"
  repository = "https://kubernetes-sigs.github.io/external-dns"
  chart      = "external-dns"
  version    = "1.24.0"

  values = [yamlencode({
    provider = { name = "aws" }
    serviceAccount = {
      name = "external-dns"
    }
    env = [{ name = "AWS_DEFAULT_REGION", value = var.region }]

    sources       = ["ingress", "service"]
    domainFilters = [var.domain_name]

    # sync: удаляет записи, когда удаляется Ingress (upsert-only оставил бы мусор).
    # Трогает только свои записи: рядом с каждой кладёт TXT с этим владельцем.
    policy     = "sync"
    registry   = "txt"
    txtOwnerId = module.eks.cluster_name
  })]

  depends_on = [
    module.eks,
    module.external_dns_pod_identity,
  ]
}
