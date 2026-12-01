resource "google_container_cluster" "main" {
  project  = google_project.this.project_id
  name     = "lab"
  location = var.zone

  network    = google_compute_network.main.id
  subnetwork = google_compute_subnetwork.gke.id

  # `initial_node_count` と `node_config` を書かず、デフォルトのノードプールなしで作る
  # ノードプールは `google_container_node_pool` で別途管理する

  release_channel {
    channel = "REGULAR"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes = true
  }

  control_plane_endpoints_config {
    dns_endpoint_config {
      allow_external_traffic = true
    }
    ip_endpoints_config {
      enabled = false
    }
  }

  datapath_provider = "ADVANCED_DATAPATH"

  workload_identity_config {
    workload_pool = "${google_project.this.project_id}.svc.id.goog"
  }

  # 消すときは `false` にしてapplyしてからdestroyする
  deletion_protection = true
}
