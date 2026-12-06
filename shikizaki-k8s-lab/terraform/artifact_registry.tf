locals {
  # コンテナイメージのリポジトリ。AppProjectごとに1つ作り、名前はAppProjectと同じにする
  # Artifact Registryの権限はリポジトリ単位でしか付けられないため、pushできる範囲を分けるために分ける
  image_repositories = toset([])

  # イメージをpushしてよいGitHubのリポジトリ。キーは <AppProject>-<アプリ>
  # repository：pushする先（上のimage_repositoriesのどれか）
  # github_repository_id：アプリのGitHubリポジトリの数字のID（`gh api repos/<持ち主>/<リポジトリ> --jq .id` で調べる）
  # 持ち主のGitHubアカウントは、github_actions.tfのgithub_owner_idsにも入れる
  image_pushers = {}
}

resource "google_artifact_registry_repository" "app" {
  for_each = local.image_repositories

  project       = google_project.this.project_id
  location      = var.region
  repository_id = each.key
  format        = "DOCKER"

  # 保存容量の無料枠は0.5GBまで（請求先アカウント全体で）であることを考慮して削除ポリシーを設定する。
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

# ノードがリポジトリからイメージをpullするための権限
resource "google_artifact_registry_repository_iam_member" "gke_node_reader" {
  for_each = google_artifact_registry_repository.app

  project    = each.value.project
  location   = each.value.location
  repository = each.value.name
  role       = "roles/artifactregistry.reader"
  member     = google_service_account.gke_node.member
}

# アプリのリポジトリのGitHub Actionsだけが、そのAppProjectのリポジトリにpushできる
# サービスアカウントを作らず、Workload Identity Federationの主体（リポジトリのID）に直接付ける
resource "google_artifact_registry_repository_iam_member" "github_writer" {
  for_each = local.image_pushers

  project    = google_artifact_registry_repository.app[each.value.repository].project
  location   = google_artifact_registry_repository.app[each.value.repository].location
  repository = google_artifact_registry_repository.app[each.value.repository].name
  role       = "roles/artifactregistry.writer"
  member     = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository_id/${each.value.github_repository_id}"
}
