variable "suffix" {
  type        = string
  description = "Suffix in bucket name"
  default     = "create-bucket-folder"
}

variable "project_id" {
  description = "Google Cloud project ID for this example."
  type        = string
  default     = "example-project-id"
}

variable "folders_list" {
  description = "List of folders to be created inside the GCS bucket."
  type        = list(string)
  default     = ["example/inbound", "example/archive"]
}