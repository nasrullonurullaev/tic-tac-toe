# State в том же S3-бакете, но под своим ключом: destroy этой папки
# не трогает global и bootstrap.
terraform {
  backend "s3" {
    bucket       = "ttt-tfstate-636768316295"
    key          = "eks/terraform.tfstate"
    region       = "eu-central-1"
    profile      = "pc"
    encrypt      = true
    use_lockfile = true
  }
}
