output "release_name" {
  description = "Jenkins Helm release name"
  value       = helm_release.jenkins.name
}

output "namespace" {
  description = "Jenkins Kubernetes namespace"
  value       = helm_release.jenkins.namespace
}

output "status" {
  description = "Jenkins Helm release status"
  value       = helm_release.jenkins.status
}
