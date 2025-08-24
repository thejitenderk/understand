# data "azurerm_subscription" "current" {}

provider "azurerm" {
  features {}
  tenant_id       = "c21de402-f789-4722-ba18-d174497688da"
  subscription_id = "32713c57-13cf-4b85-a927-a89cd52386be"
  # client_id / client_secret if using SPN; otherwise rely on az CLI/device login
}

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=3.115.0"
    }
    logic = {
      source  = "logicorg/logic"
      version = ">=0.1.6"
    }
    hashicorp-null = {
      source  = "hashicorp/null"
      version = "=3.2.4"
    }
  }
}