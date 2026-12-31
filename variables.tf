variable "cosmosdb_sql_containers" {
  description = <<EOT
Map of cosmosdb_sql_containers, attributes below
Required:
    - account_name
    - database_name
    - name
    - partition_key_paths
    - resource_group_name
Optional:
    - analytical_storage_ttl
    - default_ttl
    - partition_key_kind
    - partition_key_version
    - throughput
    - autoscale_settings (block):
        - max_throughput (optional)
    - conflict_resolution_policy (block):
        - conflict_resolution_path (optional)
        - conflict_resolution_procedure (optional)
        - mode (required)
    - indexing_policy (block):
        - composite_index (optional, block):
            - index (required, block):
                - order (required)
                - path (required)
        - excluded_path (optional, block):
            - path (required)
        - included_path (optional, block):
            - path (required)
        - indexing_mode (optional)
        - spatial_index (optional, block):
            - path (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - unique_key (block):
        - paths (required)
EOT

  type = map(object({
    account_name           = string
    database_name          = string
    name                   = string
    partition_key_paths    = list(string)
    resource_group_name    = string
    analytical_storage_ttl = optional(number)
    default_ttl            = optional(number)
    partition_key_kind     = optional(string)
    partition_key_version  = optional(number)
    throughput             = optional(number)
    autoscale_settings = optional(object({
      max_throughput = optional(number)
    }))
    conflict_resolution_policy = optional(object({
      conflict_resolution_path      = optional(string)
      conflict_resolution_procedure = optional(string)
      mode                          = string
    }))
    indexing_policy = optional(object({
      composite_index = optional(list(object({
        index = list(object({
          order = string
          path  = string
        }))
      })))
      excluded_path = optional(list(object({
        path = string
      })))
      included_path = optional(list(object({
        path = string
      })))
      indexing_mode = optional(string)
      spatial_index = optional(list(object({
        path = string
      })))
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    unique_key = optional(list(object({
      paths = set(string)
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.indexing_policy == null || (v.indexing_policy.composite_index == null || alltrue([for item in v.indexing_policy.composite_index : (length(item.index) >= 1)]))
      )
    ])
    error_message = "Each index list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        length(v.name) >= 1 && length(v.name) <= 255
      )
    ])
    error_message = "must be between 1 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        can(regex("^[-a-z0-9]{3,50}$", v.account_name))
      )
    ])
    error_message = "must be 3 - 50 characters long, and contain only letters, numbers and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        length(v.database_name) >= 1 && length(v.database_name) <= 255
      )
    ])
    error_message = "must be between 1 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        alltrue([for x in v.partition_key_paths : length(x) > 0])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.partition_key_kind == null || (contains(["Hash", "MultiHash"], v.partition_key_kind))
      )
    ])
    error_message = "must be one of: \"Hash\", \"MultiHash\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.partition_key_version == null || (v.partition_key_version >= 1 && v.partition_key_version <= 2)
      )
    ])
    error_message = "must be between 1 and 2"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.conflict_resolution_policy == null || (contains(["Custom", "LastWriterWins"], v.conflict_resolution_policy.mode))
      )
    ])
    error_message = "must be one of: \"Custom\", \"LastWriterWins\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.conflict_resolution_policy == null || (v.conflict_resolution_policy.conflict_resolution_path == null || (length(v.conflict_resolution_policy.conflict_resolution_path) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.conflict_resolution_policy == null || (v.conflict_resolution_policy.conflict_resolution_procedure == null || (length(v.conflict_resolution_policy.conflict_resolution_procedure) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.throughput == null || ((v.throughput >= 400) && ((v.throughput % 100) == 0))
      )
    ])
    error_message = "all of: must be at least 400; must be divisible by 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.autoscale_settings == null || (v.autoscale_settings.max_throughput == null || ((v.autoscale_settings.max_throughput >= 1000) && ((v.autoscale_settings.max_throughput % 1000) == 0)))
      )
    ])
    error_message = "all of: must be at least 1000; must be divisible by 1000"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.analytical_storage_ttl == null || (v.analytical_storage_ttl >= -1)
      )
    ])
    error_message = "must be at least -1"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.default_ttl == null || (v.default_ttl >= -1)
      )
    ])
    error_message = "must be at least -1"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.unique_key == null || alltrue([for item in v.unique_key : (alltrue([for x in item.paths : length(x) > 0]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.indexing_policy == null || (v.indexing_policy.indexing_mode == null || (contains(["consistent", "none"], v.indexing_policy.indexing_mode)))
      )
    ])
    error_message = "must be one of: \"consistent\", \"none\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.indexing_policy == null || (v.indexing_policy.included_path == null || alltrue([for item in v.indexing_policy.included_path : (length(item.path) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.indexing_policy == null || (v.indexing_policy.excluded_path == null || alltrue([for item in v.indexing_policy.excluded_path : (length(item.path) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.indexing_policy == null || (v.indexing_policy.composite_index == null || alltrue([for item in v.indexing_policy.composite_index : (alltrue([for item in item.index : (length(item.path) > 0)]))]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.indexing_policy == null || (v.indexing_policy.composite_index == null || alltrue([for item in v.indexing_policy.composite_index : (alltrue([for item in item.index : (contains([for v in ["ascending", "descending"] : lower(v)], lower(item.order)))]))]))
      )
    ])
    error_message = "must be one of: \"ascending\", \"descending\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_sql_containers : (
        v.indexing_policy == null || (v.indexing_policy.spatial_index == null || alltrue([for item in v.indexing_policy.spatial_index : (length(item.path) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
}

