variable "location" {
  default = "westus2"
}

variable "sebt_rg_name" {
  default = "rg-sebt-dev-az-react"
}

variable "log_analytics_ws_name" {  
  default = "sebt2-d-law-usw-react"
}

#====================== Virutal Network ========================

variable "virutal_network_name" {
  default = "sebt2-d-vnet2-usw-react"
}

variable "network_params" {
  description = "CIDR configuration for the extended hub VNet and its subnets"
  type = object({
    address_space          = string
    appservice_subnet_cidr = string
    vm_subnet_cidr         = string
    storage_subnet_cidr    = string
    sql_subnet_cidr        = string
    keyvault_subnet_cidr   = string
    bastion_subnet_cidr    = string
    devops_agent_subnet_cidr = string
  })

  default = {
    # ---------- VNet address space ----------
    # address space has 10.220.0.0/20 (gives 4096 IPs)
    # Each resource gets its own /24 subnet (256 IPs each). This is usually a safe starting point.
    # You can increase some subnets (like VM or App Service) to /23 if you expect higher demand.

    address_space = "10.220.0.0/20"

    # ---------- Subnet CIDRs ----------
    storage_subnet_cidr        = "10.220.0.0/24"
    vm_subnet_cidr             = "10.220.1.0/24"
    appservice_subnet_cidr     = "10.220.2.0/24"
    sql_subnet_cidr            = "10.220.3.0/24"
    keyvault_subnet_cidr       = "10.220.4.0/24"
    bastion_subnet_cidr        = "10.220.5.0/24"
    devops_agent_subnet_cidr   = "10.220.6.0/24"
  }
}

#====================== Network Securty Group - NSG ========================
variable "nsg_name" {
  default = "sebt2-d-nsg-usw-react"
}

variable "nsg_connections" {
  description = "NSG rules for Databricks subnets"
  default = {
    deny_outbound_ssh = {
      name                       = "Custom.Deny-Outbound-Internet-ssh22",
      source_address_prefix      = "VirtualNetwork",
      source_port_range          = "*"
      destination_port_range     = "22"
      protocol                   = "Tcp",
      destination_address_prefix = "Internet",
      access                     = "Deny"
      priority                   = 110
      direction                  = "Outbound"
    },
    deny_outbound_http = {
      name                       = "Custom.Deny-Outbound-Internet-tcp80",
      source_address_prefix      = "VirtualNetwork",
      source_port_range          = "*"
      destination_port_range     = "80"
      protocol                   = "Tcp",
      destination_address_prefix = "Internet",
      access                     = "Deny"
      direction                  = "Outbound"
      priority                   = 111
    }
  }
}

