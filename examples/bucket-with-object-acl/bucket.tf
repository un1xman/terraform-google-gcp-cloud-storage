module "bucket" {
  source                      = "../.."
  project_id                  = local.project_id
  name                        = "${local.project_name}-cs-us-bucket-with-object-acl-${random_id.random_bucket_suffix.hex}"
  location                    = "US"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = false
  labels = {
    team        = "example"
    application = "cloud-storage-example"
  }

  object_access_control = [{
    object = "file.txt"
    role   = "READER"
    entity = "user-reader@example.com"
    },
    {
      object = "file.txt"
      role   = "OWNER"
      entity = "user-owner@example.com"
  }]
}

resource "random_id" "random_bucket_suffix" {
  byte_length = 2
}
