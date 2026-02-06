terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.31.0"
    }
    tls = {
      source = "hashicorp/tls"
    }

    local = {
        source = "hashicorp/local"
    }
  }
}

provider "aws" {
  # Configuration options
  region = "us-east-1"
}