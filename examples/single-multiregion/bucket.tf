module "bucket" {
  source                      = "../.."
  project_id                  = local.project_id
  name                        = "${local.project_name}-cs-us-single-multiregion-${random_id.random_bucket_suffix.hex}"
  location                    = "US"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = false
  labels = {
    team        = "example"
    application = "cloud-storage-example"
  }

  versioning = true

  iam_members = [{
    role   = "roles/storage.admin"
    member = "group:storage-admins@example.com"
  }]
}

resource "random_id" "random_bucket_suffix" {
  byte_length = 2
}
