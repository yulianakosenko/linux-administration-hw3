module "jenkins" {
  source = "../modules/jenkins"

  namespace    = "jenkins"
  storage_size = "8Gi"
}

module "argo_cd" {
  source = "../modules/argo_cd"

  namespace = "argocd"
}

resource "kubernetes_service_account" "jenkins_kaniko" {
  metadata {
    name      = "jenkins-kaniko"
    namespace = "jenkins"

    annotations = {
      "eks.amazonaws.com/role-arn" = var.jenkins_kaniko_role_arn
    }
  }

  depends_on = [
    module.jenkins
  ]
}

resource "kubernetes_config_map" "kaniko_ecr_config" {
  metadata {
    name      = "kaniko-ecr-config"
    namespace = "jenkins"
  }

  data = {
    "config.json" = jsonencode({
      credHelpers = {
        "339262218427.dkr.ecr.eu-central-1.amazonaws.com" = "ecr-login"
      }
    })
  }

  depends_on = [
    module.jenkins
  ]
}

resource "helm_release" "metrics_server" {
  name             = "metrics-server"
  repository       = "https://kubernetes-sigs.github.io/metrics-server/"
  chart            = "metrics-server"
  namespace        = "kube-system"
  create_namespace = false
  wait             = true
  timeout          = 300
}


resource "helm_release" "app_of_apps" {
  name             = "app-of-apps"
  chart            = "${path.module}/../modules/argo_cd/charts"
  namespace        = "argocd"
  create_namespace = false
  wait             = true
  timeout          = 300

  depends_on = [module.argo_cd]
}
