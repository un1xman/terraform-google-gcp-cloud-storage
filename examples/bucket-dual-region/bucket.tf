module "bucket" {
  source                      = "../.."
  project_id                  = local.project_id
  name                        = "${local.project_name}-cs-nam4-bucket-dual-region-${random_id.random_bucket_suffix.hex}"
  location                    = "NAM4"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = false
  labels = {
    team        = "example"
    application = "cloud-storage-example"
  }

  iam_members = [{
    role   = "roles/storage.admin"
    member = "user:storage-admin@example.com"
  }]
}

resource "random_id" "random_bucket_suffix" {
  byte_length = 2
}
