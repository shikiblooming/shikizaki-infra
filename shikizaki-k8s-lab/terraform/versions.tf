terraform {
  required_version = "~> 1.17"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }

  # stateはshikizaki-seedプロジェクトのバケットに設置
  backend "gcs" {
    bucket = "shikizaki-tfstate-osaka"
    prefix = "shikizaki-k8s-lab"
  }
}
