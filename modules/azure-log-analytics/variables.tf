variable "workspace_name" {
  description = "Name of the logging workspace cluster"
}

variable "rg_name" {
  type        = string
  description = "Name of the resource group"
}

variable "location" {
  type        = string
  description = "Location of the Workspace"
}

variable "sku" {
  type        = string
  description = "Default SKU plan for log analytics workspace. Other choices: Free, PerNode, Premium, Standard, Standalone, Unlimited"
  default     = "PerGB2018"
}

variable "retention" {
  type        = number
  description = "The workspace data retention in days. Possible values range between 30 and 730"
  default     = 90
  #set to 90 days in accordance with IMG MSA-LOA-01.02
}
variable "solutions" {
  default=[]
  # In case you need to install monitoring solutions along with your log analytics, define them in the following format
  # default = [
  #    {
  #      name = "AzureActivity"
  #      publisher     = "Microsoft"
  #      product       = "OMSGallery/AzureActivity"
  #    },
  #    {
  #       next solution here
  #    },
  #  ]
}

variable "tags" {
  type        = map(string)
  description = "The tags to associate with this resource group."
  default     = {
    creator_source = "module"
  }
}

variable "daily_quota_gb" {
  type= number
  description = "Daily cap for limiting the data being logged in the log analytics workspace. Default = unlimited"
  default = null
}