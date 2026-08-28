resource "helm_release" "reloader" {
  name       = "reloader"
  repository = "https://stakater.github.io/stakater-charts"
  chart      = "reloader"
  version    = "2.2.2"

  namespace        = "kube-system"
  create_namespace = false

  wait    = true
  timeout = 300
}
