output "configure_kubectl" {
  description = "Command to update kubeconfig for this cluster"
  value       = module.retail_app_eks.configure_kubectl
}

output "ecr_repository_urls" {
  description = "URLs of the retail application ECR repositories"
  value = {
    for name, repository in aws_ecr_repository.retail :
    name => repository.repository_url
  }
}