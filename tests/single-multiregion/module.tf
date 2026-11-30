provider "random" {}

module "test" {
  source = "../../examples/single-multiregion"
}
