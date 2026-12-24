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

output "argocd_admin_password_command" {
  description = "PowerShell command to retrieve the initial Argo CD admin password"
  value       = "$encoded = kubectl -n ${var.namespace} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}'; [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encoded))"
}
