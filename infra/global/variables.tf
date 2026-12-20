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

# ID видны в https://api.github.com/repos/<owner>/<repo> (поля owner.id и id).
variable "github_owner_id" {
  description = "Неизменяемый числовой ID владельца репозитория на GitHub"
  type        = string
  default     = "61620246"
}

variable "github_repo_id" {
  description = "Неизменяемый числовой ID репозитория на GitHub"
  type        = string
  default     = "1502401232"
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

variable "domain_name" {
  description = "Домен, зарегистрированный в Route 53 (зона создана при регистрации)"
  type        = string
  default     = "nasrullonurullaev.com"
}

variable "ecr_keep_images" {
  description = "Сколько последних образов хранить в ECR"
  type        = number
  default     = 20
}
