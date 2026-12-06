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
  description = "GKEクラスタの名前"
  type        = string
  default     = "lab"
}

variable "members" {
  description = "kubectlで自分のnamespaceを見られる参加者。キーは参加者の呼び名（RoleBindingの名前に使う）"
  type = map(object({
    # Googleアカウントのメールアドレス
    email = string
    # 見られるnamespace
    namespaces = optional(list(string), [])
    # trueにすると、argocdやkube-systemも含めたすべてのnamespaceで同じことができる（今後増えるnamespaceも含む）
    # execでArgo CDやESOのPodに入れるため、実質的に管理者と同じになる
    all_namespaces = optional(bool, false)
    # 値を入れられるSecret Managerの箱（例：example-hello-env）
    secrets = optional(list(string), [])
  }))
  default = {}
}
