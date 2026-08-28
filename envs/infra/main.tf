module "vpc" {
source = "../../modules/vpc"
vpc_cidr = var.vpc_cidr
clustername = var.clustername
public_subnet_1 = var.public_subnet_1
public_subnet_2 = var.public_subnet_2
private_subnet_1 = var.private_subnet_1
private_subnet_2 = var.private_subnet_2
}

module "git" {
source = "../../modules/git"
}

module "eks" {
source = "../../modules/eks"
clustername = var.clustername
vpc_id = module.vpc.vpc_id
git_terraform_role = module.git.git_terraform_role
git_app_role = module.git.git_app_role
private_subnets = module.vpc.private_subnets
}

