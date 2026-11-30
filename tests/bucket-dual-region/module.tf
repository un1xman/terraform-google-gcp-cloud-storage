provider "random" {}

module "test" {
  source = "../../examples/bucket-dual-region"
}
