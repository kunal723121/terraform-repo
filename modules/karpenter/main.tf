module "karpenter" {
source = "terraform-aws-modules/eks/aws//modules/karpenter"
version = "21.24.0"
cluster_name = var.clustername
enable_inline_policy = "true"
}

resource "kubernetes_namepsace" "karpenter" {
metadata {
name = "karpenter"
}
}

resource "kubernetes_service_account" "karpenter_sa" {
metadata {
name = "karpenter"
namespace = "karpenter"
}
depends_on = [
kubernetes_namespace.karpenter
]
}

resource "aws_eks_pod_identity_association" "karpenter" {
cluster_name = var.clustername
namespace = "karpenter"
service_account = kubernetes_service_account.karpenter_sa.metadata[0].name
role_arn = module.karpenter.iam_role_arn
depends_on = [
  kubernetes_namespace.karpenter,
  kubernetes_service_account.karpenter_sa
]
}

resource "helm_release" "karpenter_crd" {
repository = "oci://public.ecr.aws/karpenter"
version = "1.3.0"
name ="karpenter-crd"
chart = "karpenter-crd"
create_namespace = false
namespace = "karpenter"
wait = true
timeout = 300
depends_on = [ kubernetes_namespace.karpenter  ]
}

resource "helm_release" "karpenter" {
repository = "oci://public.ecr.aws/karpenter" 
version = "1.3.0"
name = "karpenter"
chart = "karpenter"
create_namespace = false
namespace = "karpenter"
wait = true
timeout = 600

set = [ 
  {
    name = "settings.clusterName"
    value = var.clustername
  },
  {
    name = "settings.clusterEndpoint"
    value = var.endpoint
  },
  {
    name = "serviceAccount.create"
    value = "false"
  },
  {
    name = "serviceAccount.name" 
    value = kubernetes_service_account.karpenter_sa.metadata[0].name
  }
]

depends_on = [
  aws_eks_pod_identity_association.karpenter,
  helm_release.karpenter_crd
]

}

resource "kubernetes_manifest" "ec2_node_class" {
  manifest = {
    apiVersion = "karpenter.k8s.aws/v1"
    kind       = "EC2NodeClass"

    metadata = {
      name = "default"
    }

    spec = {
      amiFamily = "AL2023"
      
      amiSelectorTerms = [
        
        {

          alias = "al2023@latest" 
        
        }
      ]
      role = module.karpenter.node_iam_role_name

      subnetSelectorTerms = [
        {
          tags = {
            "karpenter.sh/discovery" = var.clustername
          }
        }
      ]

      securityGroupSelectorTerms = [
        {
          tags = {
            "karpenter.sh/discovery" = var.clustername
          }
        }
      ]
    }
  }

  depends_on = [
    helm_release.karpenter
  ]
}

resource "kubernetes_manifest" "nodepool" {
  manifest = {
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"

    metadata = {
      name = "default"
    }

    spec = {

      limits = {
        cpu = "100"
      }

      disruption = {
        consolidationPolicy = "WhenEmptyOrUnderutilized"
        consolidateAfter    = "10m"
      }

      template = {
        spec = {

          nodeClassRef = {
            group = "karpenter.k8s.aws"
            kind  = "EC2NodeClass"
            name  = "default"
          }

          requirements = [

            {
              key      = "kubernetes.io/arch"
              operator = "In"
              values   = ["amd64"]
            },

            {
              key      = "kubernetes.io/os"
              operator = "In"
              values   = ["linux"]
            },

            {
              key      = "karpenter.sh/capacity-type"
              operator = "In"
              values   = ["on-demand"]
            },

            {
              key      = "karpenter.k8s.aws/instance-category"
              operator = "In"
              values   = ["t","c", "m", "r"]
            }
          ]
        }
      }
    }
  }

  depends_on = [
    kubernetes_manifest.ec2_node_class
  ]
}








