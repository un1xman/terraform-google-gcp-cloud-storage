module "bucket" {
  source                      = "../.."
  project_id                  = local.project_id
  name                        = "${local.project_name}-cs-usea4-bucket-folder-creation-${random_id.random_bucket_suffix.hex}"
  location                    = "US-EAST4"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = true
  labels = {
    team        = "example"
    application = "cloud-storage-example"
  }

  versioning = true

  folders_list = ["example/inbound", "example/archive"]
}

resource "random_id" "random_bucket_suffix" {
  byte_length = 2
}
