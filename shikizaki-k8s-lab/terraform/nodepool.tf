# この組織では、安全のため、デフォルトのCompute Engineサービスアカウントに権限が自動で付かないようにしている。
# そのため、ノード専用のサービスアカウントを作り、必要な権限だけを付ける
resource "google_service_account" "gke_node" {
  project      = google_project.this.project_id
  account_id   = "gke-node"
  display_name = "GKE node"
}

# ノードがログとメトリクスを書き込むための、GKE推奨の最小限のロール
resource "google_project_iam_member" "gke_node_default" {
  project = google_project.this.project_id
  role    = "roles/container.defaultNodeServiceAccount"
  member  = google_service_account.gke_node.member
}

resource "google_container_node_pool" "general" {
  project  = google_project.this.project_id
  name     = "general"
  location = var.zone
  cluster  = google_container_cluster.main.name

  initial_node_count = 1

  node_count = var.node_pool_running ? null : 0

  dynamic "autoscaling" {
    for_each = var.node_pool_running ? [1] : []
    content {
      total_min_node_count = 1
      total_max_node_count = 2
      location_policy      = "ANY"
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type = "e2-medium"
    spot         = true
    disk_type    = "pd-standard"
    disk_size_gb = 30

    service_account = google_service_account.gke_node.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    # Workload Identityを使うために必要
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    shielded_instance_config {
      enable_secure_boot = true
    }
  }

  depends_on = [google_project_iam_member.gke_node_default]

  lifecycle {
    # 0台に縮めると、GKE側の初期台数も0になる。この値の違いはノードプールの作り直しになるため、無視する
    # （初期台数は、ノードプールを作るときにしか使わない）
    ignore_changes = [initial_node_count]
  }
}
