module "vpc" {
source = "terraform-aws-modules/vpc/aws"
version = "6.6.1"
name = "kunal-vpc"
cidr = var.vpc_cidr

azs = ["eu-north-1a" , "eu-north-1b"]
public_subnets = [var.public_subnet_1 , var.public_subnet_2]
private_subnets = [var.private_subnet_1 , var.private_subnet_2]

enable_nat_gateway = true
enable_dns_support = true
enable_dns_hostnames = true

public_subnet_tags = {
   
  "kubernetes.io/role/elb" = 1
  "kubernetes.io/cluster/${var.clustername}" = "shared"

}

private_subnet_tags = {
  "karpenter.sh/discovery" = var.clustername
  "kubernetes.io/role/internal-elb" = 1
  "kubernetes.io/cluster/${var.clustername}" = "shared"
}

}
