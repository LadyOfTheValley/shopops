
locals {
  ecr_repositories = toset([
    "retail-ui",
    "retail-catalog",
    "retail-cart",
    "retail-orders",
    "retail-checkout"
  ])
}

resource "aws_ecr_repository" "retail" {
  for_each = local.ecr_repositories

  name                 = each.value
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = module.tags.result
}
