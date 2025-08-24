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
  }
}