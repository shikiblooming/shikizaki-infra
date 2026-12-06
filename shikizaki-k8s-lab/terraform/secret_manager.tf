locals {
  # シークレットを使うアプリ
  apps = toset([
    "argocd",
    "discord01-bot",
  ])
}

# アプリごとに1つ作り、そのアプリのシークレットは、JSONにまとめて入れる。
# 値はstateに残さないよう、Terraformでは入れずに、gcloudで新しいバージョンとして追加する。
resource "google_secret_manager_secret" "app_env" {
  for_each = local.apps

  project   = google_project.this.project_id
  secret_id = "${each.key}-env"

  replication {
    user_managed {
      replicas {
        location = var.region
      }
    }
  }

  depends_on = [google_project_service.this]
}
