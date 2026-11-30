module "bucket" {
  source                      = "../.."
  project_id                  = local.project_id
  name                        = "${local.project_name}-cs-usea4-multi-prefix-lifecycle-${random_id.random_bucket_suffix.hex}"
  location                    = "US-EAST4"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = true
  labels = {
    team        = "example"
    application = "cloud-storage-example"
  }

  versioning = true

  lifecycle_rules = [
    {
      action = {
        type = "Delete"
      }
      condition = {
        age            = 5
        matches_prefix = "test_prefix,test_prefix1" // list of matching prefixes should be passed as string with comma separated values
      }
    },
    {
      action = {
        type = "Delete"
      }
      condition = {
        age            = 3
        matches_suffix = "test_suffix,test_suffix1" // // list of matching suffixes should be passed as string with comma separated values
      }
    }
  ]

}

resource "random_id" "random_bucket_suffix" {
  byte_length = 2
}
