module "bucket" {
  source                      = "../.."
  project_id                  = local.project_id
  name                        = "${local.project_name}-cs-usea4-lifecycle-${random_id.random_bucket_suffix.hex}"
  location                    = "US-EAST4"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = true
  labels = {
    team        = "example"
    application = "cloud-storage-example"
  }

  versioning = true

  lifecycle_rules = [{
    action = {
      type = "Delete"
    }
    condition = {
      age        = 2
      with_state = "ARCHIVED"
    }
  }]
}

resource "random_id" "random_bucket_suffix" {
  byte_length = 2
}
