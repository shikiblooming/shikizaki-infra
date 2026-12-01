resource "google_compute_network" "main" {
  project = google_project.this.project_id
  name    = "main"

  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  depends_on = [google_project_service.this]
}

resource "google_compute_subnetwork" "gke" {
  project = google_project.this.project_id
  name    = "gke-${var.region}"
  region  = var.region
  network = google_compute_network.main.id

  # ノード（VM）のIPアドレス
  ip_cidr_range = "10.10.0.0/20"

  # GKEのPodとServiceのIPアドレス（VPCネイティブクラスタで使うセカンダリ範囲）
  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.20.0.0/16"
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.30.0.0/20"
  }

  # 外部IPを持たないノードからでも、Artifact RegistryなどのGoogleのAPIにアクセスできるようにする
  private_ip_google_access = true
}
