variable "resource_group" {
}
variable "nsg_name" {
}
variable "connections" {
  #  type = map(object({
  #   name                                       = optional(string,"default")
  #   description                                = optional(string,"")
  #   protocol                                   = optional(string,"Tcp")
  #   source_port_range                          = optional(string,"*")
  #   source_port_ranges                         = optional(list(string),[])
  #   destination_port_range                     = optional(string,"*")
  #   destination_port_ranges                    = optional(list(string),[])
  #   source_address_prefix                      = optional(string,"")
  #   source_address_prefixes                    = optional(list(string),[])
  #   destination_address_prefix                 = optional(string,"")
  #   destination_address_prefixes               = optional(list(string),[])
  #   source_application_security_group_ids      = optional(list(string),[])
  #   destination_application_security_group_ids = optional(list(string),[])
  #   access                                     = optional(string,"Deny")
  #   priority                                   = number
  #   direction                                  = optional(string,"")
  # }))

  description = <<EOT
  "name" is a string set as name of the rule. If not present, Rule_<PRIORITY> would be set as name.
  "priority" an integer required per rule definition and must be unique per each direction.
  "access" may be defined as allow or deny. The value has been made case-insenstive as the module will automatically convert the input value to "Title" format to avoid throwing errors. If not present, defaults to allow
  "direction" may be defined as inbound or outbound. The value has been made case-insenstive as the module will automatically convert the input value to "Title" format to avoid throwing errors. Defaults to inbound, if not defined 
  "protocol" may be define as one of Tcp, Udp, Icmp, Esp, Ah or wildcard  for all protocols  (case insensitive). If not set, defaults to Tcp
  none or only one of "source_port_range" or "source_port_ranges" must be present inside a rule. If none is present, source_port_range="" would be default
  none or only one of "destination_port_range" or "destination_port_ranges" must be present inside a rule. If none is present, destination_port_range="" would be default
  none or only one of "source_address_prefix", "source_address_prefixex" or "source_application_security_group_ids" may exist in a rule. If none is defined, source_address_prefix="VirtualNetwork" would be set
  none or only one of "destination_address_prefix", "destination_address_prefixex" or "destination_application_security_group_ids" may exist in a rule. If none is defined, destination_address_prefix="VirtualNetwork" would be set
 EOT
  default     = {}

  validation {
    condition = alltrue([for obj in var.connections : can(obj.source_address_prefix) ? true : provider::logic::nand(can(obj.source_address_prefixes), can(obj.source_application_security_group_ids))])

    error_message = "Only one of source_address_prefixes, source_address_prefix or source_application_security_group_ids may exist. If none is set, default value would be source_address_prefix=\"*\""
  }
  validation {
    condition = alltrue(flatten([
      for obj in var.connections : [can(lookup(obj, "source_address_prefixes")) ? [
        for v in lookup(obj, "source_address_prefixes") :
        can(cidrhost(v, 0))] : [true]
      ]]
    ))

    error_message = "source_address_prefixes may include only CIDR, no service tags allowed"
  }
  validation {
    condition = alltrue(flatten([
      for obj in var.connections : [can(lookup(obj, "destination_address_prefixes")) ? [
        for v in lookup(obj, "destination_address_prefixes") :
        can(cidrhost(v, 0))] : [true]
      ]]
    ))

    error_message = "destination_address_prefixes may include only CIDR, no service tags allowed"
  }
  validation {
    condition = alltrue([for obj in var.connections : can(obj.destination_address_prefix) ? true : provider::logic::nand(can(obj.destination_address_prefixes), can(obj.destination_application_security_group_ids))])

    error_message = "Only one of destination_address_prefixes, destination_address_prefix or destination_application_security_group_ids may exist. If none is set, default value would be destination_address_prefix=\"*\" "
  }

  validation {
    condition = alltrue(
      [for obj in var.connections : contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], title(lower(lookup(obj, "protocol", "*"))))]
    )
    error_message = "Protocol must be one of  Tcp, Udp, Icmp, Esp, Ah or *. Default value is Tcp"
  }
  validation {
    condition = alltrue(
      [for obj in var.connections : contains(["Allow", "Deny"], title(lower(lookup(obj, "access", "Deny"))))]
    )
    error_message = "Value of access may only be Allow or Deny. Defaults to Allow"
  }

  validation {
    condition = alltrue(
      [for obj in var.connections : contains(["Inbound", "Outbound"], title(lower(lookup(obj, "direction", "Inbound"))))]
    )
    error_message = "Value of direction may only be Inbound or Outbound. Defaults to Inbound"
  }

  validation {
    condition     = alltrue(flatten([for obj in var.connections : length(split("-", lookup(obj, "source_port_range", "*"))) <= 2 ? [for k in split("-", lookup(obj, "source_port_range", "*")) : can(tonumber(k)) ? (tonumber(k) <= 65535 ? true : false) : false || k == "*"] : [false]]))
    error_message = "Either an integer or range for source_port_range in the form of 0-65535 or * to match any. If neither source_port_range nor source_port_ranges is set, source_port_range=* would be default"
  }
  validation {
    condition = can(lookup(var.connections, "source_port_ranges")) ? alltrue(flatten([
      for obj in var.connections : [
        for v in lookup(obj, "source_port_ranges") : length(split("-", v)) <= 2 ? [
        for k in split("-", v) : can(tonumber(k)) ? (tonumber(k) <= 65535 ? true : false) : false && k != "*"] : [false]
    ]])) : true
    error_message = "List of integer for source_port_ranges, range in the form of 0-65535 or * to match any, example : [\"22\",\"10-2233\"]"
  }
  validation {
    condition = alltrue([for obj in var.connections : provider::logic::nand(can(obj.source_port_range), can(obj.source_port_ranges))])

    error_message = "Only one of source_port_range or source_port_ranges may exist. If neither is set, source_port_range=* would be default"
  }

  validation {
    condition     = alltrue(flatten([for obj in var.connections : length(split("-", lookup(obj, "destination_port_range", "*"))) <= 2 ? [for k in split("-", lookup(obj, "destination_port_range", "*")) : can(tonumber(k)) ? (tonumber(k) <= 65535 ? true : false) : false || k == "*"] : [false]]))
    error_message = "Either an integer or range for destination_port_range in the form of 0-65535 or * to match any"
  }
  validation {
    condition = alltrue(flatten([
      for obj in var.connections : [
        for v in lookup(obj, "destination_port_ranges", ["*"]) : length(split("-", v)) <= 2 ? [
        for k in split("-", v) : can(tonumber(k)) ? (tonumber(k) <= 65535 ? true : false) : false || k == "*"] : [false]
    ]]))
    error_message = "List of integer for destination_port_ranges, range in the form of 0-65535 or * to match any, example : [\"22\",\"10-2233\"]"
  }
  validation {
    condition = alltrue([for obj in var.connections : provider::logic::nand(can(obj.destination_port_range), can(obj.destination_port_ranges))])

    error_message = "Only one of destination_port_range or destination_port_ranges may exist. If neither is set, destination_port_range=* would be default"
  }

  validation {
    condition = length(compact(distinct([for obj in var.connections : lower(lookup(obj, "direction", "inbound")) == "inbound" ? obj.priority : null]))) == length(compact([for obj in var.connections : lower(lookup(obj, "direction", "inbound")) == "inbound" ? obj.priority : null]))

    error_message = "Priorities of the rules must be unique among all inbound connections"
  }

  validation {
    condition = length(compact(distinct([for obj in var.connections : lower(lookup(obj, "direction", "inbound")) == "outbound" ? obj.priority : null]))) == length(compact([for obj in var.connections : lower(lookup(obj, "direction", "inbound")) == "outbound" ? obj.priority : null]))

    error_message = "Priorities of the rules must be unique among all outbound connections"
  }
}
variable "outbound_ports" {
  default = []
}
variable "logging" {
  description = "Logging category"
  default     = null
}
variable "log_analytics_workspace_id" {
  default = ""
}

variable "metrics_enabled" {
  default = false
}
variable "enable_logging" {
  default = true
}
variable "tags" {
  type        = map(string)
  description = "The tags to associate with this resource group."
  default = {
    creator_source = "module"
  }
}