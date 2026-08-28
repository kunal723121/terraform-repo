resource "aws_iam_policy" "alb_policy" {
name = "alb-policy"
policy = file("${path.module}/policy.json")
}

resource "aws_iam_role" "alb_controller_role" {
  name = "alb-controller-pod-identity-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "alb_attach" {
role = aws_iam_role.alb_controller_role.name
policy_arn = aws_iam_policy.alb_policy.arn
}

resource "kubernetes_service_account" "alb_acc" {
metadata {
name = "alb-service-account"
namespace = "kube-system"
}
}

resource "aws_eks_pod_identity_association" "alb" {
cluster_name = var.clustername
namespace = "kube-system"
service_account = kubernetes_service_account.alb_acc.metadata[0].name
role_arn = aws_iam_role.alb_controller_role.arn
depends_on = [ kubernetes_service_account.alb_acc,
               aws_iam_role_policy_attachment.alb_attach
]
}

resource "helm_release" "alb_controller" {
repository = "https://aws.github.io/eks-charts"
version = "1.13.0"
name = "aws-load-balancer-controller"
chart = "aws-load-balancer-controller"
create_namespace = false   
namespace = "kube-system"
wait = true
timeout = 600
set = [
  {
    name = "clusterName"
    value = var.clustername
  },
  {
    name = "serviceAccount.create"
    value = "false"
  },
  {
    name = "serviceAccount.name"
    value = kubernetes_service_account.alb_acc.metadata[0].name
  },
  {
    name = "region"
    value = "eu-north-1"
  },
  {
    name = "vpcId" 
    value = var.vpc_id
  }
]
depends_on = [
  aws_eks_pod_identity_association.alb
]
}
























