terraform {
backend "s3" {
bucket = "kunal-app-9547"
key = "adons/terraform.tfstate"
use_lockfile = true
region = "eu-north-1"
}
}
