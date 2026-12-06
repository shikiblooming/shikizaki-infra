provider "google" {}

data "google_client_config" "default" {}

data "google_container_cluster" "main" {
  project  = var.project_id
  name     = var.cluster_name
  location = var.zone
}

provider "helm" {
  kubernetes = {
    host  = "https://${data.google_container_cluster.main.control_plane_endpoints_config[0].dns_endpoint_config[0].endpoint}"
    token = data.google_client_config.default.access_token
  }
}
