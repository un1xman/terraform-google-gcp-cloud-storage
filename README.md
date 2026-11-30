# terraform-google-gcp-cloud-storage

Terraform module that creates a Google Cloud Storage bucket, along with the access and data-management settings that usually come with it:

- Bucket IAM members (`google_storage_bucket_iam_member`)
- Object-level ACLs (`google_storage_object_access_control`), applied only when uniform bucket-level access is disabled
- Lifecycle rules, including multiple prefix and suffix matches
- Versioning, retention policy and customer-managed encryption (CMEK)
- Pre-created top-level "folders" (zero-content placeholder objects)

The module always adds a `resource-instance-name` label set to the bucket name, merged with any labels you pass.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 0.14.9 (>= 1.6 to run the `terraform test` suites) |
| hashicorp/google | < 8.0 |

## Usage

### Regional bucket with IAM

```hcl
module "bucket" {
  source = "git::https://github.com/<github-username>/terraform-google-gcp-cloud-storage.git?ref=v1.0.0"

  project_id                  = "my-project-id"
  name                        = "my-project-cs-uswe4-data"
  location                    = "US-WEST4"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = false

  labels = {
    team = "data"
  }

  iam_members = [{
    role   = "roles/storage.admin"
    member = "group:storage-admins@example.com"
  }]
}
```

### Object-level ACLs

ACLs work only when uniform bucket-level access is off. If `uniform_bucket_level_access = true`, the module ignores `object_access_control`.

```hcl
module "bucket" {
  source = "git::https://github.com/<github-username>/terraform-google-gcp-cloud-storage.git?ref=v1.0.0"

  project_id                  = "my-project-id"
  name                        = "my-project-cs-us-acl"
  location                    = "US"
  uniform_bucket_level_access = false

  object_access_control = [
    {
      object = "file.txt"
      role   = "READER"
      entity = "user-reader@example.com"
    },
    {
      object = "file.txt"
      role   = "OWNER"
      entity = "user-owner@example.com"
    },
  ]
}
```

### Lifecycle rules

`action` and `condition` are `map(string)`. To pass list-valued conditions (`matches_prefix`, `matches_suffix`, `matches_storage_class`), use a single comma-separated string.

```hcl
module "bucket" {
  source = "git::https://github.com/<github-username>/terraform-google-gcp-cloud-storage.git?ref=v1.0.0"

  project_id = "my-project-id"
  name       = "my-project-cs-usea4-logs"
  location   = "US-EAST4"
  versioning = true

  lifecycle_rules = [
    {
      action    = { type = "Delete" }
      condition = { age = 5, matches_prefix = "tmp/,cache/" }
    },
    {
      action    = { type = "SetStorageClass", storage_class = "COLDLINE" }
      condition = { age = 30 }
    },
    {
      action    = { type = "Delete" }
      condition = { age = 2, with_state = "ARCHIVED" }
    },
  ]
}
```

Supported `condition` keys: `age`, `send_age_if_zero`, `created_before`, `with_state` (or the legacy `is_live = true`), `matches_storage_class`, `num_newer_versions`, `custom_time_before`, `days_since_custom_time`, `days_since_noncurrent_time`, `noncurrent_time_before`, `matches_prefix`, `matches_suffix`.

### Folders

```hcl
module "bucket" {
  source = "git::https://github.com/<github-username>/terraform-google-gcp-cloud-storage.git?ref=v1.0.0"

  project_id   = "my-project-id"
  name         = "my-project-cs-usea4-ingest"
  location     = "US-EAST4"
  folders_list = ["inbound", "archive"]
}
```

## Examples

Complete, runnable configurations live in [examples/](examples/):

| Example | Shows |
|---------|-------|
| [bucket-single-region](examples/bucket-single-region/) | Regional bucket, IAM, and a Pub/Sub notification on object finalize |
| [bucket-dual-region](examples/bucket-dual-region/) | Dual-region bucket (`NAM4`) |
| [single-multiregion](examples/single-multiregion/) | Multi-region bucket (`US`) with versioning and group IAM |
| [bucket-with-gcp-iam](examples/bucket-with-gcp-iam/) | Granting bucket roles to a group |
| [bucket-with-object-acl](examples/bucket-with-object-acl/) | Object-level ACL input |
| [bucket-folder-creation](examples/bucket-folder-creation/) | Creating folders with `folders_list` |
| [lifecycle](examples/lifecycle/) | Deleting archived object versions |
| [lifecycle-single-match](examples/lifecycle-single-match/) | Lifecycle rules with a single prefix or suffix |
| [lifecycle-multiple-match](examples/lifecycle-multiple-match/) | Lifecycle rules with several prefixes or suffixes |

Each example reads `project_id` from its `variables.tf`, where the default is `example-project-id`. Before you apply an example, set it to a project you own.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `name` | The name of the bucket. | `string` | n/a | yes |
| `project_id` | The ID of the project to create the bucket in. | `string` | n/a | yes |
| `location` | The location of the bucket (region, dual-region or multi-region). | `string` | n/a | yes |
| `storage_class` | The Storage Class of the new bucket. | `string` | `null` | no |
| `labels` | Key/value labels to assign to the bucket. `resource-instance-name` is always added. | `map(string)` | `null` | no |
| `uniform_bucket_level_access` | Enables uniform bucket-level access. Must be `false` for `object_access_control` to take effect. | `bool` | `true` | no |
| `versioning` | Enables object versioning. | `bool` | `false` | no |
| `force_destroy` | Delete all contained objects when the bucket is destroyed. If `false`, Terraform cannot delete a non-empty bucket. | `bool` | `false` | no |
| `iam_members` | IAM members to grant roles on the bucket. | `list(object({ role = string, member = string }))` | `[]` | no |
| `object_access_control` | Object-level ACL entries. | `list(object({ role = string, entity = string, object = string }))` | `[]` | no |
| `retention_policy` | Data retention policy for objects in the bucket. | `object({ is_locked = bool, retention_period = number })` | `null` | no |
| `encryption` | Cloud KMS key used to encrypt new objects. | `object({ default_kms_key_name = string })` | `null` | no |
| `lifecycle_rules` | Lifecycle rules. See [Lifecycle rules](#lifecycle-rules). | `list(object({ action = map(string), condition = map(string) }))` | `[]` | no |
| `folders_list` | Top-level folder objects to create in the bucket. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| `bucket` | The full `google_storage_bucket` resource object. |

## Testing

Each example has a matching suite in [tests/](tests/) that uses the native `terraform test` framework. **These tests create real resources** in the project that the example's `project_id` points to.

```bash
gcloud auth application-default login
cd tests/lifecycle
terraform init
terraform test
```

The `bucket-single-region` and `lifecycle-single-match` examples have been applied against a real GCP project with google provider 7.x.

## Notes

- **Google provider 5.x and later:** `google_storage_bucket` now reports labels through `terraform_labels` and `effective_labels`. The first plan after upgrading may show a label diff. Apply it once and it goes away. You don't need to change the module.
- **Folders** are zero-content objects whose names end in `/`. They are not hierarchical-namespace folders.

## License

<!-- Add a LICENSE file (e.g. Apache-2.0 or MIT) and reference it here. -->
