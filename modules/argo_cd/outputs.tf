output "release_name" {
  description = "Argo CD Helm release name"
  value       = helm_release.argo_cd.name
}

output "namespace" {
  description = "Argo CD Kubernetes namespace"
  value       = helm_release.argo_cd.namespace
}

output "status" {
  description = "Argo CD Helm release status"
  value       = helm_release.argo_cd.status
}
