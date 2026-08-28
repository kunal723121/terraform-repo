module "alb" {
source = "../../modules/alb"
vpc_id = data.terraform_remote_state.this.outputs.vpc_id
clustername = data.terraform_remote_state.this.outputs.clustername
}

module "karpenter" {
source = "../../modules/karpenter"
clustername = data.terraform_remote_state.this.outputs.clustername
endpoint = data.terraform_remote_state.this.outputs.endpoint
}

module "reloader" {
source = "../../modules/reloader"
}

module "metrics-server" {
source = "../../modules/metrics-server"
}

module "monitoring" {
source = "../../modules/monitoring"
grafana_password = var.grafana_password
}
