resource "google_artifact_registry_repository" "apps" {
  project       = google_project.this.project_id
  location      = var.region
  repository_id = "apps"
  format        = "DOCKER"

  # 保存容量の無料枠は0.5GBまでであることを考慮して削除ポリシーを設定する。
  # Pushしてから30日間経過している場合は削除するが、イメージごとに最新から5個は必ず残す。
  cleanup_policy_dry_run = false
  cleanup_policies {
    id     = "delete-older-than-30d"
    action = "DELETE"
    condition {
      older_than = "2592000s"
    }
  }
  cleanup_policies {
    id     = "keep-recent-5"
    action = "KEEP"
    most_recent_versions {
      keep_count = 5
    }
  }

  depends_on = [google_project_service.this]
}

# ノードがこのリポジトリからイメージをpullするための権限。
resource "google_artifact_registry_repository_iam_member" "gke_node_reader" {
  project    = google_artifact_registry_repository.apps.project
  location   = google_artifact_registry_repository.apps.location
  repository = google_artifact_registry_repository.apps.name
  role       = "roles/artifactregistry.reader"
  member     = google_service_account.gke_node.member
}
