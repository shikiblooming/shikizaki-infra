terraform {
  required_version = "~> 1.17"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.6"
    }
  }

  backend "gcs" {
    bucket = "shikizaki-tfstate-osaka"
    prefix = "shikizaki-k8s-lab-members"
  }
}
