# State этой папки хранится в S3-бакете, созданном в infra/bootstrap.
# В блоке backend нельзя использовать переменные — только литералы.
terraform {
  backend "s3" {
    bucket       = "ttt-tfstate-636768316295"
    key          = "global/terraform.tfstate"
    region       = "eu-central-1"
    profile      = "pc"
    encrypt      = true
    use_lockfile = true # блокировка через S3 (Terraform 1.10+), DynamoDB не нужен
  }
}
