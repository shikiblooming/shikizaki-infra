locals {
  # このプロジェクトで使うAPI
  services = toset([
    "compute.googleapis.com",          # VPC、Cloud NAT、VM（GKEのノード）
    "container.googleapis.com",        # GKE
    "artifactregistry.googleapis.com", # コンテナイメージの保存
    "secretmanager.googleapis.com",    # Botのトークンなどの秘密情報
  ])
}

resource "google_project_service" "this" {
  for_each = local.services

  project = google_project.this.project_id
  service = each.value

  # terraform destroy でリソースを消すときに、APIまで無効にしないようにする
  disable_on_destroy = false
}
