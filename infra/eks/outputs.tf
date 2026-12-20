output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "argocd_ui" {
  value = "kubectl --context ttt-eks -n argocd port-forward svc/argocd-server 8443:443  ->  https://localhost:8443 (логин admin)"
}

output "argocd_admin_password_command" {
  value = "kubectl --context ttt-eks -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | % { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($_)) }"
}

# Перед terraform destroy: удалить root → Argo CD удалит игру, контроллер — ALB,
# ExternalDNS — DNS-запись. kubectl ждёт, пока всё это закончится.
output "before_destroy" {
  value = "kubectl --context ttt-eks -n argocd delete application root"
}

# Скопируй и выполни после apply — добавит кластер в ~/.kube/config.
output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.region} --profile ${var.aws_profile} --alias ttt-eks"
}
