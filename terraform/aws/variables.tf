variable "primary_region" {
  description = "Primary AWS region for production and staging clusters"
  type        = string
  default     = "us-east-1"
}

variable "dr_region" {
  description = "DR AWS region for disaster recovery cluster"
  type        = string
  default     = "us-west-2"
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.28"
}