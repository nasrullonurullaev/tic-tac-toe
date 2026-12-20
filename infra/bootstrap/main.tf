# Bootstrap: S3-бакет для Terraform state остальных папок + месячный бюджет.
# State этой папки хранится ЛОКАЛЬНО (terraform.tfstate рядом с файлом):
# бакета для него ещё не существует — его создаёт этот же код.
#
# Запуск:
#   terraform init
#   terraform plan
#   terraform apply

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "region" {
  description = "AWS-регион проекта"
  type        = string
  default     = "eu-central-1"
}

variable "aws_profile" {
  description = "Профиль AWS CLI (~/.aws/config)"
  type        = string
  default     = "pc"
}

variable "budget_limit_usd" {
  description = "Месячный бюджет в долларах"
  type        = number
  default     = 20
}

variable "budget_email" {
  description = "Почта для оповещений о бюджете (задаётся в terraform.tfvars, не коммитится)"
  type        = string
}

provider "aws" {
  region  = var.region
  profile = var.aws_profile

  # Эти теги автоматически ставятся на все ресурсы — удобно искать и считать расходы.
  default_tags {
    tags = {
      Project   = "tic-tac-toe"
      ManagedBy = "terraform"
      Stack     = "bootstrap"
    }
  }
}

# Номер аккаунта — чтобы имя бакета было уникальным во всём мире.
data "aws_caller_identity" "current" {}

# ---------- S3-бакет для Terraform state ----------

resource "aws_s3_bucket" "tfstate" {
  bucket = "ttt-tfstate-${data.aws_caller_identity.current.account_id}"

  # Защита от случайного `terraform destroy`: потерять state — значит
  # потерять связь Terraform со всей инфраструктурой.
  lifecycle {
    prevent_destroy = true
  }
}

# Версионирование: если state испортится, можно вернуть прошлую версию.
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Шифрование всех объектов в бакете.
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Полностью закрыть публичный доступ: в state бывают секреты.
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Старые версии state храним 90 дней, потом удаляем — чтобы не копились.
resource "aws_s3_bucket_lifecycle_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    id     = "expire-old-state-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }

  depends_on = [aws_s3_bucket_versioning.tfstate]
}

# ---------- Бюджет ----------

resource "aws_budgets_budget" "monthly" {
  name         = "tic-tac-toe-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.budget_limit_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # Письмо, когда фактические расходы достигли 80% бюджета.
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.budget_email]
  }

  # Письмо, когда ПРОГНОЗ на месяц превышает бюджет — предупреждает заранее.
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.budget_email]
  }
}

# ---------- Выходные данные ----------

output "state_bucket" {
  description = "Имя бакета — вставить в backend \"s3\" в infra/global/backend.tf"
  value       = aws_s3_bucket.tfstate.bucket
}

output "region" {
  value = var.region
}
