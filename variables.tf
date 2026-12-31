variable "workload" {
  description = "Short workload or application name used in CAF naming (mysql-<workload>-<environment>[-<location_short>][-<instance>])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}

variable "name_override" {
  description = "Explicit resource name. Retain the mysql- prefix."
  type        = string
  default     = null
  validation {
    condition     = length(var.name_override == null ? local.generated_name : var.name_override) <= 60 && can(regex("^mysql-[a-z0-9]+(-[a-z0-9]+)*$", var.name_override == null ? local.generated_name : lower(var.name_override)))
    error_message = "Use a mysql- name of at most 60 characters with alphanumeric segments and single hyphens."
  }
}

variable "resource_group_name" {
  description = "Existing resource group that owns the resource."
  type        = string
  nullable    = false
}

variable "location" {
  description = "Azure region for the resource."
  type        = string
  nullable    = false
}

variable "enable_default_tags" {
  description = "When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Map of resource tags to apply to the resources. Overrides default tags on matching keys."
  type        = map(string)
  default     = {}
}

variable "monitoring" {
  description = "Optional metric rules scoped to this resource. Per-rule action groups override the shared list."
  type = object({
    activity_alerts = optional(map(object({
      enabled          = optional(bool, true)
      operation_name   = string
      status           = optional(string)
      action_group_ids = optional(list(string))
    })), {})
    diagnostics      = optional(object({ workspace_id = string }))
    enabled          = optional(bool, true)
    instance         = optional(string)
    action_group_ids = optional(list(string), [])
    alerts = optional(map(object({
      metric_name    = string
      aggregation    = optional(string, "Average")
      operator       = optional(string, "GreaterThanOrEqual")
      threshold      = optional(number)
      severity_alias = optional(string)
      dynamic_threshold = optional(object({
        alert_sensitivity        = optional(string, "Medium")
        evaluation_total_count   = optional(number, 4)
        evaluation_failure_count = optional(number, 4)
        ignore_data_before       = optional(string)
      }))
      severity           = optional(number, 2)
      enabled            = optional(bool, true)
      description        = optional(string)
      frequency          = optional(string, "PT1M")
      window_size        = optional(string, "PT5M")
      runbook_url        = optional(string)
      webhook_properties = optional(map(string), {})
      dimensions         = optional(map(object({ operator = optional(string, "Include"), values = list(string) })), {})
      action_group_ids   = optional(list(string))
    })), {})
  })
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for alert in values(var.monitoring.alerts) : (alert.threshold == null) != (alert.dynamic_threshold == null)])
    error_message = "Each alert requires either threshold or dynamic_threshold."
  }
}

variable "private_endpoint_enabled" {
  description = "Create a private endpoint and its private DNS zone group."
  type        = bool
  default     = false
  nullable    = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for the private endpoint. Required when enabled."
  type        = string
  default     = null
  validation {
    condition     = !var.private_endpoint_enabled || try(trimspace(var.private_endpoint_subnet_id) != "", false)
    error_message = "Provide private_endpoint_subnet_id when enabling the private endpoint."
  }
}

variable "private_dns_zone_ids" {
  description = "Private DNS zone IDs for the endpoint. Supply at least one when enabled."
  type        = list(string)
  default     = []
  nullable    = false
  validation {
    condition = !var.private_endpoint_enabled || (
      length(var.private_dns_zone_ids) > 0 &&
      alltrue([for id in var.private_dns_zone_ids : try(trimspace(id) != "", false)])
    )
    error_message = "Provide nonempty private_dns_zone_ids when enabling the private endpoint."
  }
}

variable "public_network_access_enabled" {
  description = "Allow the public service endpoint."
  type        = bool
  default     = false
  nullable    = false
}

variable "administrator_password" {
  description = "Write-only server administrator password."
  type        = string
  nullable    = false
  ephemeral   = true
  sensitive   = true
  validation {
    condition     = length(var.administrator_password) >= 12 && length(var.administrator_password) <= 128
    error_message = "Use 12 to 128 characters and meet the engine complexity policy."
  }
}

variable "password_version" {
  description = "Increment to apply a new password."
  type        = number
  default     = 1
  nullable    = false
  validation {
    condition     = var.password_version >= 1 && floor(var.password_version) == var.password_version
    error_message = "Use a positive integer."
  }
}

variable "administrator_login" {
  description = "Administrator login."
  type        = string
  default     = "dboperator"
  nullable    = false
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,30}$", var.administrator_login)) && !contains(["admin", "root", "postgres", "azure_superuser", "azure_pg_admin", "mysql"], lower(var.administrator_login))
    error_message = "Use a non-reserved administrator name."
  }
}

variable "engine_version" {
  description = "Database engine version."
  type        = string
  default     = "8.4"
  nullable    = false
}

variable "sku_name" {
  description = "Azure compute SKU."
  type        = string
  default     = "B_Standard_B1ms"
  nullable    = false
}

variable "storage_gb" {
  description = "Initial storage in GiB."
  type        = number
  default     = 32
  nullable    = false
  validation {
    condition     = var.storage_gb >= 20 && var.storage_gb <= 16384 && floor(var.storage_gb) == var.storage_gb
    error_message = "Choose a supported storage size."
  }
}

variable "backup_retention_days" {
  description = "Backup retention in days."
  type        = number
  default     = 14
  nullable    = false
  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35 && floor(var.backup_retention_days) == var.backup_retention_days
    error_message = "Use 7 to 35 whole days."
  }
}

variable "geo_redundant_backup_enabled" {
  description = "Enable geo-redundant backups in supported regions."
  type        = bool
  default     = false
  nullable    = false
}

variable "high_availability_mode" {
  description = "Optional SameZone or ZoneRedundant standby."
  type        = string
  default     = null
  validation {
    condition     = var.high_availability_mode == null ? true : contains(["SameZone", "ZoneRedundant"], var.high_availability_mode) && !startswith(var.sku_name, "B_")
    error_message = "Choose SameZone or ZoneRedundant with a non-burstable SKU."
  }
}

variable "databases" {
  description = "Named application databases."
  type        = set(string)
  default     = []
  nullable    = false
  validation {
    condition     = length(distinct([for n in var.databases : lower(n)])) == length(var.databases) && alltrue([for n in var.databases : can(regex("^[a-z][a-z0-9_]{0,62}$", n)) && !contains(["postgres", "template0", "template1", "mysql", "information_schema", "performance_schema", "sys"], n)])
    error_message = "Use lowercase non-system database names."
  }
}
