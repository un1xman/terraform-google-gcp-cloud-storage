provider "random" {}

module "test" {
  source = "../../examples/lifecycle-multiple-match"
}
