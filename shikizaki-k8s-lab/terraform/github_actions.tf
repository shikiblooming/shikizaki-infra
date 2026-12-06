locals {
  # GitHub ActionsからこのプロジェクトのGoogle Cloudを使ってよいGitHubアカウント
  # アカウント名は変えられ、別の人が同じ名前を取り直せるため、変わらない数字のIDで指定する
  # IDは `gh api users/<アカウント名> --jq .id` で調べる
  github_owner_ids = {
    shikiblooming = "348050304"
  }
}

# GitHub ActionsのOIDCトークンを受け付けるためのリソース
# GitHub Actionsから一時的なトークンでGoogle Cloudを使えるようにする
resource "google_iam_workload_identity_pool" "github" {
  project                   = google_project.this.project_id
  workload_identity_pool_id = "github"
  display_name              = "GitHub Actions"

  depends_on = [google_project_service.this]
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = google_project.this.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  display_name                       = "GitHub Actions"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.repository"          = "assertion.repository"
    "attribute.repository_id"       = "assertion.repository_id"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
  }

  attribute_condition = "assertion.repository_owner_id in [${join(", ", [for id in values(local.github_owner_ids) : "'${id}'"])}]"
}
