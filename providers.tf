terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }
  backend "s3" {
    bucket       = "task-one-backend"
    key          = "terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
    profile      = "my_account"
    kms_key_id   = "arn:aws:kms:us-east-1:324062893129:key/86011383-981f-42a6-8a0b-4c8470f20806"
  }
}

provider "aws" {
  profile = "my_account"
}
