locals {
  # 管理用プロジェクトで使うAPI
  admin_services = toset([
    "billingbudgets.googleapis.com", # 予算アラート
  ])
}

resource "google_project_service" "admin" {
  for_each = local.admin_services

  project = google_project.admin.project_id
  service = each.value

  # terraform destroy でリソースを消すときに、APIまで無効にしないようにする
  disable_on_destroy = false
}
