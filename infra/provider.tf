terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 6.0"
        }
    }
}

provider "aws" {
  region = "us-east-1"
  access_key = "aws-floci"
  secret_key = "aws-floci-secret"

  skip_credentials_validation = true
  skip_metadata_api_check = true
  skip_requesting_account_id = true 
  s3_use_path_style = true

  endpoints {
    dynamodb = "http://floci:4566"
    secretsmanager = "http://floci:4566"
    lambda = "http://floci:4566"
    apigateway = "http://floci:4566"
    apigatewayv2 = "http://floci:4566"
    ecr = "http://floci:4566"
    iam = "http://floci:4566"
    sts = "http://floci:4566"
    sqs = "http://floci:4566"
    sns = "http://floci:4566"
    s3 = "http://floci:4566"
  }
}