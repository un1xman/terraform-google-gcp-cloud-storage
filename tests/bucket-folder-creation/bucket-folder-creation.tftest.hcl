run "setup" {
  command = apply

  module {
    source = "./"
  }

  assert {
    condition     = sort(output.folders_list) == sort(["example/inbound", "example/archive"])
    error_message = "Required folders are not created in the bucket"
  }

  assert {
    condition     = output.bucket.storage_class == "STANDARD"
    error_message = "Storage class must be 'STANDARD'"
  }

  # Assert labels
  assert {
    condition     = lookup(output.bucket.labels, "resource-instance-name", "fail") == output.bucket.name
    error_message = "Label 'resource-instance-name' is not set"
  }

  assert {
    condition     = lookup(output.bucket.labels, "team", "fail") == "example"
    error_message = "Label 'team' is not set"
  }

  assert {
    condition     = lookup(output.bucket.labels, "application", "fail") == "cloud-storage-example"
    error_message = "Label 'application' is not set"
  }

}
