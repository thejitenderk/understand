module "vnet_core" {
  depends_on                 = [module.log_analytics_ws]
  source                     = "./modules/azure-virutal-network"
  name                       = var.virutal_network_name
  resource_group_name        = data.azurerm_resource_group.sebt_react_rg.name
  location                   = data.azurerm_resource_group.sebt_react_rg.location
  log_analytics_workspace_id = module.log_analytics_ws.id
  metrics_enabled            = true
  address_space              = [var.network_params.address_space]
  # ddos_protection_plan       = var.ddos_protection_plan
  diag_name                  = "mondiag-vnet-project-hub"
  tags                       = merge(local.tags, { purpose = "VirtualNetwork Hub" })

  subnets = {
    storage_snet = {
      subnet_name        = "snet-storage"
      subnet_cidr        = [var.network_params.storage_subnet_cidr]
      service_endpoint   = ["Microsoft.Storage"]
      delegation_name    = ""
      delegation_service = ""
      delegation_actions = []
    },
    vm_snet = {
      subnet_name        = "snet-vm"
      subnet_cidr        = [var.network_params.vm_subnet_cidr]
      service_endpoint   = ["Microsoft.Storage", "Microsoft.KeyVault"]
      delegation_name    = ""
      delegation_service = ""
      delegation_actions = []
    },
    appservice_snet = {
      subnet_name        = "snet-appservice"
      subnet_cidr        = [var.network_params.appservice_subnet_cidr]
      service_endpoint   = []
      delegation_name    = ""
      delegation_service = ""
      delegation_actions = []
    },
    sql_snet = {
      subnet_name        = "snet-sql"
      subnet_cidr        = [var.network_params.sql_subnet_cidr]
      service_endpoint   = ["Microsoft.Storage", "Microsoft.Sql"]
      delegation_name    = ""
      delegation_service = ""
      delegation_actions = []
    },
    keyvault_snet = {
      subnet_name        = "snet-keyvault"
      subnet_cidr        = [var.network_params.keyvault_subnet_cidr]
      service_endpoint   = ["Microsoft.KeyVault"]
      delegation_name    = ""
      delegation_service = ""
      delegation_actions = []
    },
    bastion_snet = {
      subnet_name        = "snet-bastion"
      subnet_cidr        = [var.network_params.bastion_subnet_cidr]
      service_endpoint   = ["Microsoft.Storage", "Microsoft.KeyVault"]
      delegation_name    = ""
      delegation_service = ""
      delegation_actions = []
    },
    devops_agent_snet = {
      subnet_name        = "snet-devops-agent"
      subnet_cidr        = [var.network_params.devops_agent_subnet_cidr]
      service_endpoint   = ["Microsoft.Storage", "Microsoft.KeyVault"]
      delegation_name    = ""
      delegation_service = ""
      delegation_actions = []
    },
  }
}

# module "nsg_core" {
#   depends_on                 = [module.vnet_core]
#   source                     = "./modules/azure-network-security-groups"
#   nsg_name                   = var.nsg_name
#   resource_group             = data.azurerm_resource_group.sebt_react_rg
#   connections                = []
#   log_analytics_workspace_id = module.log_analytics_ws.id
# }

# resource "azurerm_subnet_network_security_group_association" "nsg_storage_snet_association" {
#   depends_on                = [module.nsg_core]
#   subnet_id                 = module.vnet_core.subnets_map["storage_snet"]
#   network_security_group_id = module.nsg_core.id
# }

# resource "azurerm_subnet_network_security_group_association" "nsg_vm_snet_association" {
#   depends_on                = [module.nsg_core]
#   subnet_id                 = module.vnet_core.subnets_map["vm_snet"]
#   network_security_group_id = module.nsg_core.id
# }

# resource "azurerm_subnet_network_security_group_association" "nsg_appservice_snet_association" {
#   depends_on                = [module.nsg_core]
#   subnet_id                 = module.vnet_core.subnets_map["appservice_snet"]
#   network_security_group_id = module.nsg_core.id
# }

# resource "azurerm_subnet_network_security_group_association" "nsg_sql_snet_association" {
#   depends_on                = [module.nsg_core]
#   subnet_id                 = module.vnet_core.subnets_map["sql_snet"]
#   network_security_group_id = module.nsg_core.id
# }

# resource "azurerm_subnet_network_security_group_association" "nsg_keyvault_snet_association" {
#   depends_on                = [module.nsg_core]
#   subnet_id                 = module.vnet_core.subnets_map["keyvault_snet"]
#   network_security_group_id = module.nsg_core.id
# }

# resource "azurerm_subnet_network_security_group_association" "nsg_bastion_snet_association" {
#   depends_on                = [module.nsg_core]
#   subnet_id                 = module.vnet_core.subnets_map["bastion_snet"]
#   network_security_group_id = module.nsg_core.id
# }

# resource "azurerm_subnet_network_security_group_association" "nsg_devops_agent_snet_association" {
#   depends_on                = [module.nsg_core]
#   subnet_id                 = module.vnet_core.subnets_map["devops_agent_snet"]
#   network_security_group_id = module.nsg_core.id
# }
