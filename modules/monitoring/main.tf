resource "helm_release" "monitoring" {
  name       = "kube-prometheus-stack"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = "75.6.2"
  create_namespace = true
  namespace = "monitoring"

  wait    = true
  timeout = 900

  values = [
    yamlencode({
      grafana = {
        adminUser     = "admin"
        adminPassword = var.grafana_password

        service = {
          type = "ClusterIP"
        }

        ingress = {
          enabled          = true
          ingressClassName = "alb"

          annotations = {
            "alb.ingress.kubernetes.io/scheme"          = "internal"
            "alb.ingress.kubernetes.io/target-type"     = "ip"
          }

          hosts = []
          paths = ["/"]
        }

        persistence = {
          enabled = true
          size    = "10Gi"
        }
      }

      prometheus = {
        service = {
          type = "ClusterIP"
        }

        prometheusSpec = {
          retention = "15d"

          storageSpec = {
            volumeClaimTemplate = {
              spec = {
                accessModes = ["ReadWriteOnce"]

                resources = {
                  requests = {
                    storage = "20Gi"
                  }
                }
              }
            }
          }
        }
      }

      alertmanager = {
        alertmanagerSpec = {
          storage = {
            volumeClaimTemplate = {
              spec = {
                accessModes = ["ReadWriteOnce"]

                resources = {
                  requests = {
                    storage = "5Gi"
                  }
                }
              }
            }
          }
        }
      }
    })
  ]
}
