data "terraform_remote_state" "this" {
backend = "s3" 
config = {
bucket = "kunal-app-9547"
key = "infra/terraform.tfstate"
region = "eu-north-1"
}
}


