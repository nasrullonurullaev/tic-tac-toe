module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.30"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # API кластера доступен из интернета, чтобы kubectl работал с ноутбука.
  # Без IAM-аутентификации туда всё равно не пустит.
  endpoint_public_access = true

  # Тот, кто делает apply (пользователь pc), — администратор кластера.
  enable_cluster_creator_admin_permissions = true

  # Отключено ради цены и прав: KMS-ключ стоит $1/мес и удаляется только
  # через 7+ дней (каждый apply создавал бы новый), логи — это CloudWatch.
  # В проде оба включают.
  create_kms_key              = false
  encryption_config           = null
  enabled_log_types           = []
  create_cloudwatch_log_group = false

  # Базовые компоненты кластера, их обновляет AWS.
  addons = {
    vpc-cni = {
      before_compute = true # сеть подов нужна до появления узлов
    }
    eks-pod-identity-agent = {
      before_compute = true # даст подам IAM-права (пригодится для контроллеров)
    }
    kube-proxy = {}
    coredns    = {}
  }

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = var.node_instance_types
      capacity_type  = var.node_capacity_type

      # Не читать версию AMI из SSM (у pc нет ssm:GetParameter): без неё
      # AWS при создании берёт последний AMI для этой версии Kubernetes.
      use_latest_ami_release_version = false

      min_size     = 1
      max_size     = 3
      desired_size = var.node_count
    }
  }
}
