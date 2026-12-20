# AWS Load Balancer Controller: видит в кластере Ingress с классом "alb"
# и создаёт под него Application Load Balancer в AWS.
#
# ВАЖНО перед terraform destroy: сначала удали приложения с Ingress
# (helm uninstall ttt). Балансировщик создаёт контроллер, а не Terraform;
# если снести контроллер раньше, ALB останется висеть, а destroy VPC
# зависнет на его security group.

# IAM-роль для контроллера через Pod Identity: только под с сервис-аккаунтом
# kube-system/aws-load-balancer-controller получает эти права.
module "aws_lb_controller_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "~> 2.12"

  name = "aws-lb-controller"

  # Готовая политика из модуля: ELB, target groups, security groups.
  attach_aws_lb_controller_policy = true

  associations = {
    this = {
      cluster_name    = module.eks.cluster_name
      namespace       = "kube-system"
      service_account = "aws-load-balancer-controller"
    }
  }
}

resource "helm_release" "aws_lb_controller" {
  name       = "aws-load-balancer-controller"
  namespace  = "kube-system"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = "3.8.0"

  values = [yamlencode({
    clusterName = module.eks.cluster_name
    # Явно, чтобы контроллер не лез за этим в метаданные EC2.
    region = var.region
    vpcId  = module.vpc.vpc_id
    serviceAccount = {
      name = "aws-load-balancer-controller"
    }
  })]

  # Роль и узлы должны существовать до установки; при destroy — наоборот.
  depends_on = [
    module.eks,
    module.aws_lb_controller_pod_identity,
  ]
}
