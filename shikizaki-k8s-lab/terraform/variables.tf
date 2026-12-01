variable "org_id" {
  description = "組織ID"
  type        = string
}

variable "billing_account" {
  description = "プロジェクトに紐付ける請求先アカウントID"
  type        = string
}

variable "project_id" {
  description = "作成するGCPプロジェクトID"
  type        = string
  default     = "shikizaki-k8s-lab"
}

variable "region" {
  description = "リージョン"
  type        = string
  default     = "asia-northeast1"
}

variable "zone" {
  description = "ゾーン"
  type        = string
  default     = "asia-northeast1-a"
}
