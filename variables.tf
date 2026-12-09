variable "nginx_deployments" {
  description = <<EOT
Map of nginx_deployments, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku
Optional:
    - automatic_upgrade_channel
    - capacity
    - email
    - tags
    - auto_scale_profile (block):
        - max_capacity (required)
        - min_capacity (required)
        - name (required)
    - frontend_private (block):
        - allocation_method (required)
        - ip_address (required)
        - subnet_id (required)
    - frontend_public (block):
        - ip_address (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - network_interface (block):
        - subnet_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - web_application_firewall (block):
        - activation_state_enabled (required)
EOT

  type = map(object({
    location                  = string
    name                      = string
    resource_group_name       = string
    sku                       = string
    automatic_upgrade_channel = optional(string)
    capacity                  = optional(number)
    email                     = optional(string)
    tags                      = optional(map(string))
    auto_scale_profile = optional(list(object({
      max_capacity = number
      min_capacity = number
      name         = string
    })))
    frontend_private = optional(list(object({
      allocation_method = string
      ip_address        = string
      subnet_id         = string
    })))
    frontend_public = optional(object({
      ip_address = optional(list(string))
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    network_interface = optional(list(object({
      subnet_id = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    web_application_firewall = optional(object({
      activation_state_enabled = bool
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        length(v.sku) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: UserAssigned, SystemAssigned, SystemAssigned, UserAssigned"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.capacity == null || (v.capacity > 0)
      )
    ])
    error_message = "must be positive"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.auto_scale_profile == null || alltrue([for item in v.auto_scale_profile : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.auto_scale_profile == null || alltrue([for item in v.auto_scale_profile : (item.min_capacity > 0)])
      )
    ])
    error_message = "must be positive"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.auto_scale_profile == null || alltrue([for item in v.auto_scale_profile : (item.max_capacity > 0)])
      )
    ])
    error_message = "must be positive"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.email == null || (length(v.email) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.frontend_public == null || (v.frontend_public.ip_address == null || (alltrue([for x in v.frontend_public.ip_address : length(x) > 0])))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.frontend_private == null || alltrue([for item in v.frontend_private : (contains(["Dynamic", "Static"], item.allocation_method))])
      )
    ])
    error_message = "must be one of: Dynamic, Static"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.automatic_upgrade_channel == null || (contains(["stable", "preview"], v.automatic_upgrade_channel))
      )
    ])
    error_message = "must be one of: stable, preview"
  }
  validation {
    condition = alltrue([
      for k, v in var.nginx_deployments : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

