data "google_project" "current" {
  project_id = var.project_id
}

locals {
  project_name = "example"
  project_id   = var.project_id
}
