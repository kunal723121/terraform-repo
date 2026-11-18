module "eks" {
source = "terraform-aws-modules/eks/aws"
version = "21.24.0"
name = var.clustername

vpc_id = var.vpc_id
subnet_ids = var.private_subnets

authentication_mode = "API"
endpoint_private_access = true
endpoint_public_access = true

access_entries = {
ec2 = {
principal_arn = "arn:aws:sts::506953261533:assumed-role/awsaccess/i-0104b5b166f6e173c"
  policy_aasociations = {
    deploy = {
      policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy" 
    
    access_scope = {

      type = "cluster"

    }  
    }
}
}
terraform_cicd = {
  principal_arn = var.git_terraform_role
    policy_associations = {
      deploy = {
        policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy" 
      
      access_scope = {
        type = "cluster"
    }  
    }
  }
}

app_cicd = {
  principal_arn = var.git_app_role
    policy_associations = {
      deploy = {
        policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
      access_scope = {
        type = "namespace"
        namespace = ["pods"]
    }  
    }
  }
}

}

addons = {
eks-pod-identity-agent = {
most_recent = true 
}
vpc-cni = {
most_recent = true
}
coredns = {
most_recent = true
}
kube-proxy = {
most_recent = true
}
}

node_security_group_tags = {
    "karpenter.sh/discovery" = var.clustername
  }

eks_managed_node_groups = {
default = {
instance_types = ["t3.small"]
desired_size = 2
max_size = 3
min_size = 1
}
}
}
