resource "helm_release" "jenkins" {
  name             = "jenkins"
  repository       = "https://charts.jenkins.io"
  chart            = "jenkins"
  namespace        = var.namespace
  create_namespace = true

  values = [
    templatefile("${path.module}/values.yaml", {
      namespace    = var.namespace
      storage_size = var.storage_size
    })
  ]
}
