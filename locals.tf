locals {
  # Local variables for resource tags
  tag_creator                = "Terraform"
  tag_rg_owner               = "owner"
  tags = {
    creator            = local.tag_creator
    ResourceGroupOwner = local.tag_rg_owner
  }
}