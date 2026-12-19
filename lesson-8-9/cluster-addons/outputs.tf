output "jenkins_namespace" {
  description = "Jenkins Kubernetes namespace"
  value       = module.jenkins.namespace
}

output "jenkins_status" {
  description = "Jenkins Helm release status"
  value       = module.jenkins.status
}

output "argocd_namespace" {
  description = "Argo CD Kubernetes namespace"
  value       = module.argo_cd.namespace
}

output "argocd_status" {
  description = "Argo CD Helm release status"
  value       = module.argo_cd.status
}
