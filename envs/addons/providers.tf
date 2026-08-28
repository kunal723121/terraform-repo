provider "aws" {
region = "eu-north-1"
}
data "aws_eks_cluster_auth" "this" {
cluster_name = data.terraform_remote_state.this.outputs.clustername
}

provider "kubernetes" {
  host                   = data.terraform_remote_state.this.outputs.endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.this.outputs.cluster_ca_certificate)
  token                  = data.aws_eks_cluster_auth.this.token
}

provider "helm" {
  kubernetes {
  host                   = data.terraform_remote_state.this.outputs.endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.this.outputs.cluster_ca_certificate)
  token                  = data.aws_eks_cluster_auth.this.token
}
}
