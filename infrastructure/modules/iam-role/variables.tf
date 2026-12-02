
variable "role_name" {
  description = "Unique IAM role name."
  type        = string

  validation {
    condition = (
      length(var.role_name) >= 1 &&
      length(var.role_name) <= 64 &&
      can(regex(
        "^[A-Za-z0-9+=,.@_-]+$",
        var.role_name
      ))
    )
    error_message = "Invalid IAM role name."
  }
}

variable "description" {
  description = "IAM role description."
  type        = string
  default     = "Managed by Terraform"
}

variable "trust_policy_json" {
  description = "IAM assume-role trust policy JSON."
  type        = string

  validation {
    condition     = can(jsondecode(var.trust_policy_json))
    error_message = "A valid JSON trust policy is required."
  }
}

variable "inline_policy_json" {
  description = "Optional inline IAM permissions policy."
  type        = string
  default     = null

  validation {
    condition = (
      var.inline_policy_json == null
      ? true
      : can(jsondecode(var.inline_policy_json))
    )
    error_message = "Inline policy must be valid JSON."
  }
}

variable "managed_policy_arns" {
  description = "Managed IAM policies to attach."
  type        = list(string)
  default     = []
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds."
  type        = number
  default     = 3600

  validation {
    condition = (
      var.max_session_duration >= 3600 &&
      var.max_session_duration <= 43200
    )
    error_message = "Duration must be 3600–43200 seconds."
  }
}

variable "permissions_boundary_arn" {
  description = "Optional IAM permissions boundary ARN."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional IAM role resource tags."
  type        = map(string)
  default     = {}
}
