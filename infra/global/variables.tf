variable "region" {
  description = "AWS-регион проекта"
  type        = string
  default     = "eu-central-1"
}

variable "aws_profile" {
  description = "Профиль AWS CLI"
  type        = string
  default     = "pc"
}

variable "github_repo" {
  description = "Репозиторий GitHub в формате owner/name, которому разрешено пушить в ECR"
  type        = string
  default     = "nasrullonurullaev/tic-tac-toe"
}

variable "github_branch" {
  description = "Ветка, из которой разрешено пушить образы"
  type        = string
  default     = "main"
}

variable "ecr_repository_name" {
  description = "Имя репозитория в ECR"
  type        = string
  default     = "tic-tac-toe"
}

variable "ecr_keep_images" {
  description = "Сколько последних образов хранить в ECR"
  type        = number
  default     = 20
}
