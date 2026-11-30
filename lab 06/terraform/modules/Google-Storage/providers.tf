terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
    }
  }
}

provider "google" {
  credentials = file("${path.root}/gcp-identity.json")
  project     = var.gcp_project
  region      = var.gcp_region
}
