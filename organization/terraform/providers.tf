provider "google" {}

# Budget APIは、ユーザーの認証情報で呼ぶときにAPIの利用枠を数えるプロジェクト（quota project）の指定が必要。
# 予算のリソースだけ、管理用プロジェクトを quota project にして呼び出す
provider "google" {
  alias                 = "billing"
  billing_project       = var.admin_project_id
  user_project_override = true
}
