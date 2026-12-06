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
