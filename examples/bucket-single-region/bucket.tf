module "bucket" {
  source                      = "../.."
  project_id                  = local.project_id
  name                        = "${local.project_name}-cs-uswe4-bucket-single-region-${random_id.random_bucket_suffix.hex}"
  location                    = "US-WEST4"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = true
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

module "test-topic" {
  source     = "terraform-google-modules/pubsub/google"
  version    = "8.5.0"
  project_id = local.project_id
  topic      = "example-topic"
}

data "google_pubsub_topic" "example_topic" {
  project   = local.project_id
  name      = "example-topic"

  depends_on = [module.test-topic]
}
# Cloud Storage publishes bucket notifications as its own service agent
# (service-<PROJECT_NUMBER>@gs-project-accounts.iam.gserviceaccount.com),
# so that identity needs publisher rights on the topic.
data "google_storage_project_service_account" "gcs_account" {
  project = local.project_id
}

resource "google_pubsub_topic_iam_member" "gcs_topic_member" {
  project = local.project_id
  topic   = "example-topic"
  role    = "roles/pubsub.publisher"
  member  = data.google_storage_project_service_account.gcs_account.member

  depends_on = [data.google_pubsub_topic.example_topic]
}

resource "google_storage_notification" "example_pubsub_notification" {
  bucket             = module.bucket.bucket.name
  payload_format     = "JSON_API_V1"
  topic              = data.google_pubsub_topic.example_topic.id
  event_types        = ["OBJECT_FINALIZE"]
  object_name_prefix = "example/"

  depends_on = [google_pubsub_topic_iam_member.gcs_topic_member, module.test-topic]
}