variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "aws_profile" {
  type    = string
  default = "pc"
}

variable "cluster_name" {
  type    = string
  default = "ttt"
}

variable "kubernetes_version" {
  type    = string
  default = "1.37"
}

variable "domain_name" {
  type    = string
  default = "nasrullonurullaev.com"
}

# Откуда Argo CD берёт манифесты. Репозиторий публичный, ключи не нужны.
variable "gitops_repo_url" {
  type    = string
  default = "https://github.com/nasrullonurullaev/tic-tac-toe.git"
}

variable "gitops_revision" {
  type    = string
  default = "main"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

# Spot в 3–4 раза дешевле, но AWS может забрать узел с предупреждением
# за 2 минуты. Для учёбы это нормально; несколько типов — меньше шанс,
# что spot кончится сразу у всех.
variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium", "t3a.medium"]
}

variable "node_capacity_type" {
  type    = string
  default = "SPOT"
}

variable "node_count" {
  type    = number
  default = 2
}
