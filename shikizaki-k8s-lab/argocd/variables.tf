variable "project_id" {
  description = "クラスタがあるGCPプロジェクトID"
  type        = string
  default     = "shikizaki-k8s-lab"
}

variable "zone" {
  description = "クラスタのゾーン"
  type        = string
  default     = "asia-northeast1-a"
}

variable "cluster_name" {
  description = "Argo CDを入れるGKEクラスタの名前"
  type        = string
  default     = "lab"
}
