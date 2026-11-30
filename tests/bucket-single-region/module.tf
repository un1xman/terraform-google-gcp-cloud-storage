provider "random" {}

module "test" {
  source = "../../examples/bucket-single-region"
}
