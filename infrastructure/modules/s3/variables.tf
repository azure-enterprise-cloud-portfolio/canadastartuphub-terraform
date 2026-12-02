
variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string

  validation {
    condition = (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex(
        "^[a-z0-9][a-z0-9.-]*[a-z0-9]$",
        var.bucket_name
      ))
    )

    error_message = "Provide a valid lowercase S3 bucket name."
  }
}

variable "environment" {
  description = "Environment: dev or prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be dev or prod."
  }
}

variable "versioning_enabled" {
  description = "Enable S3 object versioning."
  type        = bool
  default     = false
}

variable "lifecycle_rules" {
  description = "Lifecycle expiration rules by object prefix."

  type = map(object({
    prefix          = string
    expiration_days = number
  }))

  default = {}

  validation {
    condition = alltrue([
      for name, rule in var.lifecycle_rules :
      length(name) > 0 &&
      length(rule.prefix) > 0 &&
      endswith(rule.prefix, "/") &&
      rule.expiration_days >= 1 &&
      floor(rule.expiration_days) == rule.expiration_days
    ])

    error_message = "Each lifecycle rule needs a prefix ending in / and positive integer expiration_days."
  }
}

variable "tags" {
  description = "Additional AWS resource tags."
  type        = map(string)
  default     = {}
}
