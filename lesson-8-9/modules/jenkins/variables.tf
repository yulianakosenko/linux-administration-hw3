variable "namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "storage_size" {
  description = "Persistent storage size for Jenkins"
  type        = string
  default     = "8Gi"
}
