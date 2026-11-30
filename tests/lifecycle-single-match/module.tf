provider "random" {}

module "test" {
  source = "../../examples/lifecycle-single-match"
}
