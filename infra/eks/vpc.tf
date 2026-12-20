locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}

# Сеть: в каждой из двух зон публичная подсеть (балансировщики, NAT)
# и приватная (узлы кластера — снаружи до них не достучаться).
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.9"

  name = var.cluster_name
  cidr = var.vpc_cidr
  azs  = local.azs

  # /16 режем на /20: 4096 адресов на подсеть. VPC CNI даёт каждому поду
  # реальный IP из подсети, поэтому приватные подсети берём крупными.
  private_subnets = [for i, _ in local.azs : cidrsubnet(var.vpc_cidr, 4, i)]
  public_subnets  = [for i, _ in local.azs : cidrsubnet(var.vpc_cidr, 8, 48 + i)]

  # NAT — выход узлов в интернет (скачивать образы и т. п.).
  # В проде по NAT на зону; у нас один, это ~$35 в месяц вместо ~$70.
  enable_nat_gateway = true
  single_nat_gateway = true

  # По этим меткам AWS Load Balancer Controller найдёт, где ставить балансировщики.
  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
  }
}
