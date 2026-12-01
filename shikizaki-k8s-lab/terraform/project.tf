resource "google_project" "this" {
  name            = "K8s Lab"
  project_id      = var.project_id
  org_id          = var.org_id
  billing_account = var.billing_account

  # default VPC は作らない
  auto_create_network = false

  # terraform destroy でプロジェクトごと消えないようにする。消したいときは `DELETE` に変えてからapplyする
  deletion_policy = "PREVENT"
}
