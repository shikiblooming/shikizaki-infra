locals {
  member_namespaces = {
    for pair in flatten([
      for name, m in var.members : [
        for ns in m.namespaces : {
          key       = "${name}/${ns}"
          name      = name
          email     = m.email
          namespace = ns
        }
      ]
    ]) : pair.key => pair
  }

  member_secrets = {
    for pair in flatten([
      for name, m in var.members : [
        for s in m.secrets : {
          key    = "${name}/${s}"
          email  = m.email
          secret = s
        }
      ]
    ]) : pair.key => pair
  }
}

# 値の追加と、古いバージョンの一覧・無効化・破棄ができる
resource "google_secret_manager_secret_iam_member" "secret_version_manager" {
  for_each = local.member_secrets

  project   = var.project_id
  secret_id = each.value.secret
  role      = "roles/secretmanager.secretVersionManager"
  member    = "user:${each.value.email}"
}

resource "google_project_iam_member" "cluster_viewer" {
  for_each = var.members

  project = var.project_id
  role    = "roles/container.clusterViewer"
  member  = "user:${each.value.email}"
}

resource "kubernetes_role_binding_v1" "tenant_member" {
  for_each = local.member_namespaces

  metadata {
    name      = "tenant-member-${each.value.name}"
    namespace = each.value.namespace
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "tenant-member"
  }

  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "User"
    name      = each.value.email
  }
}

resource "kubernetes_cluster_role_binding_v1" "tenant_member_all" {
  for_each = { for name, m in var.members : name => m if m.all_namespaces }

  metadata {
    name = "tenant-member-${each.key}"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "tenant-member"
  }

  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "User"
    name      = each.value.email
  }
}
