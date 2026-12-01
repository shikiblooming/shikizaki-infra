variable "org_id" {
  description = "組織ID"
  type        = string
}

variable "billing_account" {
  description = "請求先アカウントID"
  type        = string
}

variable "admin_project_id" {
  description = "組織や請求先アカウント単位の操作に使う管理用プロジェクトのID"
  type        = string
  default     = "shikizaki-admin"
}

variable "monthly_budget_jpy" {
  description = "請求先アカウント全体の月の予算（円）"
  type        = number
  default     = 7500
}
