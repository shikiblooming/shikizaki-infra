resource "helm_release" "root" {
  name       = "argocd-root"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.10"

  namespace = "argocd"

  values = [file("${path.module}/root-values.yaml")]

  depends_on = [helm_release.argocd]
}
