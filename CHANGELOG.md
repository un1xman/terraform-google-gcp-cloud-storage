# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-11-30

First public release.

### Added

- `google_storage_bucket` with configurable location, storage class, labels, versioning, `force_destroy`, uniform bucket-level access, retention policy and CMEK encryption.
- An automatic `resource-instance-name` label, set to the bucket name.
- Bucket IAM bindings through `iam_members`.
- Object-level ACLs through `object_access_control`, applied only when `uniform_bucket_level_access = false`.
- Lifecycle rules through `lifecycle_rules`. Conditions supported: `age`, `send_age_if_zero`, `created_before`, `with_state` and the legacy `is_live`, `num_newer_versions`, `custom_time_before`, `days_since_custom_time`, `days_since_noncurrent_time` and `noncurrent_time_before`. `matches_storage_class`, `matches_prefix` and `matches_suffix` accept comma-separated values.
- Creation of top-level folder objects through `folders_list`.
- `bucket` output that exposes the full bucket resource.
- Examples: single-region, dual-region, multi-region, IAM, object ACL, folder creation, and three lifecycle variants.
- `terraform test` suites for the examples.
- Support for Google provider versions up to and excluding 8.0.

### Fixed

- `bucket-single-region` example: the Pub/Sub topic's publisher role now goes to the Cloud Storage service agent (`gs-project-accounts`), looked up with `google_storage_project_service_account`, instead of the Pub/Sub service agent. Before this fix, creating the bucket notification failed with a 403.

[Unreleased]: https://github.com/<github-username>/terraform-google-gcp-cloud-storage/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/<github-username>/terraform-google-gcp-cloud-storage/releases/tag/v1.0.0
