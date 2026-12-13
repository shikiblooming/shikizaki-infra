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

  # 共有のPostgreSQLを使うアプリ。接続情報（DATABASE_URL）を入れる箱 `<名前>-db` を別に作る
  # 参加者が `<名前>-env` を入れ直しても、管理者が入れた接続情報が消えないように分けている
  # secret_readersにも入れておく（同じServiceAccountが読む）
  databases = toset([
    "example-hello",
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
        # 作成後は変えられない。変えると作り直しになり、入れた値も消える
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

resource "google_secret_manager_secret" "app_db" {
  for_each = local.databases

  project   = google_project.this.project_id
  secret_id = "${each.key}-db"

  replication {
    user_managed {
      replicas {
        # 作成後は変えられない。変えると作り直しになり、入れた値も消える
        location = var.region
      }
    }
  }

  depends_on = [google_project_service.this]
}

resource "google_secret_manager_secret_iam_member" "app_db_reader" {
  for_each = local.databases

  project   = google_project.this.project_id
  secret_id = google_secret_manager_secret.app_db[each.key].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "principal://iam.googleapis.com/projects/${google_project.this.number}/locations/global/workloadIdentityPools/${google_project.this.project_id}.svc.id.goog/subject/ns/${local.secret_readers[each.key].namespace}/sa/${local.secret_readers[each.key].service_account}"
}
