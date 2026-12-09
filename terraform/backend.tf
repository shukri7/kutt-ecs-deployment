terraform {
  backend "s3" {
    bucket       = "kutt-tfstate-334807430877"
    key          = "kutt/main/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
