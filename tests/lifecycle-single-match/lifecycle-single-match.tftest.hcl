run "setup" {
  command = apply

  module {
    source = "./"
  }

  assert {
    condition     = output.bucket.versioning[0].enabled == true
    error_message = "Versioning must be enabled"
  }

  assert {
    condition     = tolist(output.bucket.lifecycle_rule[0].condition)[0].matches_prefix[0] == "test_prefix"
    error_message = "Lifecycle action type should be 'Delete'"
  }

  assert {
    condition     = tolist(output.bucket.lifecycle_rule[1].condition)[0].matches_suffix[0] == "test_suffix"
    error_message = "Lifecycle action type should be 'Delete'"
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
