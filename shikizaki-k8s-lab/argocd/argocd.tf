# 最初の1回だけTerraformで入れる。その後の更新は、shikizaki-gitops の platform/argocd でArgo CD自身が行う
resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "10.20.4"

  namespace        = "argocd"
  create_namespace = true

  values = [file("${path.module}/values.yaml")]

  timeout = 600

  # Argo CDが変えた内容を、Terraformで元に戻さないようにする
  lifecycle {
    ignore_changes = all
  }
}
