locals {
  # シークレットを使うアプリ
  apps = toset([
    "argocd",
    "discord01-bot",
    "example-hello",
    "postgres",
  ])

  # シークレットをReadできるKubernetesのServiceAccount
  secret_readers = {
    "argocd"        = { namespace = "argocd", service_account = "argocd-secrets" }
    "example-hello" = { namespace = "example", service_account = "hello" }
    "postgres"      = { namespace = "postgres", service_account = "postgres-secrets" }
  }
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

resource "google_secret_manager_secret_iam_member" "app_env_reader" {
  for_each = local.secret_readers

  project   = google_project.this.project_id
  secret_id = google_secret_manager_secret.app_env[each.key].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "principal://iam.googleapis.com/projects/${google_project.this.number}/locations/global/workloadIdentityPools/${google_project.this.project_id}.svc.id.goog/subject/ns/${each.value.namespace}/sa/${each.value.service_account}"
}
