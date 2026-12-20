# Argo CD: следит за git и приводит кластер к тому, что там описано (GitOps).
# Terraform ставит только сам Argo CD и одно "корневое" приложение (root).
# root смотрит в папку deploy/argocd репозитория: каждый файл там —
# Application. Новое приложение = новый файл в git, Terraform не трогаем.

resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = "argocd"
  create_namespace = true
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.12"

  values = [yamlencode({
    # Вход только встроенным admin; SSO (dex) и уведомления не нужны.
    dex           = { enabled = false }
    notifications = { enabled = false }
  })]

  depends_on = [module.eks]
}

resource "helm_release" "argocd_root_app" {
  name       = "argocd-root-app"
  namespace  = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.10"

  values = [yamlencode({
    applications = {
      root = {
        namespace = "argocd"
        project   = "default"
        # При удалении root Argo CD сначала удалит всё, что он создал.
        finalizers = ["resources-finalizer.argocd.argoproj.io"]
        source = {
          repoURL        = var.gitops_repo_url
          targetRevision = var.gitops_revision
          path           = "deploy/argocd"
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = "argocd"
        }
        syncPolicy = {
          automated = {
            prune    = true # удалили файл из git — удалится и из кластера
            selfHeal = true # поменяли руками в кластере — вернёт как в git
          }
        }
      }
    }
  })]

  # Приложениям нужны контроллеры (ALB, DNS). При destroy порядок обратный:
  # сначала удаляются приложения, потом контроллеры.
  depends_on = [
    helm_release.argocd,
    helm_release.aws_lb_controller,
    helm_release.external_dns,
  ]
}
