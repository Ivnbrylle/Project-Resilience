terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0" # Ensures you use a modern version of the AWS provider
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}