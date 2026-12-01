resource "google_compute_router" "main" {
  project = google_project.this.project_id
  name    = "main-${var.region}"
  region  = var.region
  network = google_compute_network.main.id
}

resource "google_compute_router_nat" "main" {
  project = google_project.this.project_id
  name    = "main-${var.region}"
  region  = var.region
  router  = google_compute_router.main.name

  nat_ip_allocate_option = "AUTO_ONLY"

  # ノードだけでなく、PodのIP（セカンダリ範囲）からの通信もNATを通す
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
  subnetwork {
    name                    = google_compute_subnetwork.gke.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
