terraform{

backend "s3" {
	      bucket = "tf-state-store"
	      key = "tf/terraform.tfstate"
	      region = "us-east-1"
	      dynamodb_table = "terraform-state-lock"
	      encrypt = true
	      access_key = "test"
	      secret_key = "test"

	      skip_credentials_validation = true
	      skip_metadata_api_check     = true
	      skip_requesting_account_id  = true
	      skip_region_validation      = true
	      use_path_style              = true

	     endpoints = {
	       s3       = "http://localhost:4566"
	       dynamodb = "http://localhost:4566"
	       sts      = "http://localhost:4566"
	       iam      = "http://localhost:4566"
	     }
      	}

	required_providers {
	    	aws = {
			version = "~> 5.0"   
			source  = "hashicorp/aws"
	    	}
      }
    }


provider "aws" {
    region = "us-east-1"
    
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    access_key = "test"
    secret_key = "test"
    skip_region_validation = true
    s3_use_path_style = true
    
    endpoints {
      ec2 = "http://localhost:4566"
      s3 = "http://localhost:4566"
      dynamodb = "http://localhost:4566"
      iam = "http://localhost:4566"
      sts = "http://localhost:4566"
    }
}

resource "aws_s3_bucket" "tf_state" {
  bucket = "tf-state-store"
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "terraform_bucket_versioning" {
  bucket = aws_s3_bucket.tf_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state_crypto_conf" {
  bucket = aws_s3_bucket.tf_state.bucket
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_dynamodb_table" "tf_locks" {
  name = "terraform-state-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key = "LockID"
  attribute {
    name = "LockID"
    type = "S" 
  }
}
