resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  namespace        = "monitoring"
  create_namespace = true
  wait             = true
  timeout          = 600

  values = [yamlencode({
    grafana = { enabled = true }
    prometheus = {
      prometheusSpec = {
        retention = "7d"
      }
    }
  })]
}
