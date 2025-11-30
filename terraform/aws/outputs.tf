output "production_cluster_endpoint" {
  description = "Endpoint for production EKS cluster"
  value       = module.eks_production.cluster_endpoint
}

output "production_cluster_name" {
  description = "Name of production EKS cluster"
  value       = module.eks_production.cluster_name
}

output "staging_cluster_endpoint" {
  description = "Endpoint for staging EKS cluster"
  value       = module.eks_staging.cluster_endpoint
}

output "staging_cluster_name" {
  description = "Name of staging EKS cluster"
  value       = module.eks_staging.cluster_name
}

output "dr_cluster_endpoint" {
  description = "Endpoint for DR EKS cluster"
  value       = module.eks_dr.cluster_endpoint
}

output "dr_cluster_name" {
  description = "Name of DR EKS cluster"
  value       = module.eks_dr.cluster_name
}

output "configure_kubectl_production" {
  description = "Configure kubectl for production cluster"
  value       = "aws eks update-kubeconfig --region ${var.primary_region} --name ${module.eks_production.cluster_name}"
}

output "configure_kubectl_staging" {
  description = "Configure kubectl for staging cluster"
  value       = "aws eks update-kubeconfig --region ${var.primary_region} --name ${module.eks_staging.cluster_name}"
}

output "configure_kubectl_dr" {
  description = "Configure kubectl for DR cluster"
  value       = "aws eks update-kubeconfig --region ${var.dr_region} --name ${module.eks_dr.cluster_name}"
}