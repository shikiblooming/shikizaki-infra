# 予算など、特定のプロジェクトに属さないリソースをAPIで操作するときの quota project として使う
resource "google_project" "admin" {
  name            = "Admin"
  project_id      = var.admin_project_id
  org_id          = var.org_id
  billing_account = var.billing_account

  auto_create_network = false

  # terraform destroy でプロジェクトごと消えないようにする。消したいときは `DELETE` に変えてからapplyする
  deletion_policy = "PREVENT"
}
