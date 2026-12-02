
# ============================================================
# Canada Tech Intelligence
# Production Environment - Terraform Variables
# ============================================================

# ------------------------------------------------------------
# 1. AWS Configuration
# ------------------------------------------------------------

variable "aws_region" {
  description = "AWS region for this environment."
  type        = string
  default     = "ca-central-1"
}

variable "project" {
  description = "Project name, used in tags."
  type        = string
  default     = "canadatechintelligence-platform"

  validation {
    condition = can(
      regex(
        "^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$",
        var.project
      )
    )

    error_message = "project must be lowercase letters, numbers and hyphens (3-40 chars), no spaces."
  }
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "domain" {
  description = "Primary domain (existing public hosted zone in this account)."
  type        = string
  default     = "canadatechintelligence.ca"
}

# ------------------------------------------------------------
# 2. Route 53 - DEV Subdomain Delegation
# ------------------------------------------------------------

variable "dev_zone_name_servers" {
  description = "Name servers of dev.canadatechintelligence.ca in the dev account."
  type        = list(string)

  default = [
    "ns-1665.awsdns-16.co.uk",
    "ns-497.awsdns-62.com",
    "ns-879.awsdns-45.net",
    "ns-1352.awsdns-41.org",
  ]

  validation {
    condition = length(var.dev_zone_name_servers) == 4 && alltrue([
      for ns in var.dev_zone_name_servers :
      can(regex(
        "^ns-[0-9]+\\.awsdns-[0-9]+\\.(com|net|org|co\\.uk)$",
        ns
      ))
    ])

    error_message = "dev_zone_name_servers must be the 4 real Route 53 name servers of the dev zone (no placeholders, no trailing dot)."
  }
}

# ------------------------------------------------------------
# 3. Amazon SES
# ------------------------------------------------------------

variable "ses_from_address" {
  description = "The only From address the prod application may send as."
  type        = string
  default     = "contact@canadatechintelligence.ca"
}

variable "ses_app_inbox" {
  description = "Mailbox the prod application delivers to."
  type        = string
  default     = "contact@canadatechintelligence.ca"
}

variable "ses_alert_email" {
  description = "Receives SES reputation alarms."
  type        = string
  default     = "contact@canadatechintelligence.ca"
}

variable "ses_create_dmarc_record" {
  description = "Create _dmarc TXT (p=none). No DMARC record exists today (verified)."
  type        = bool
  default     = true
}

variable "ses_create_amplify_compute_role" {
  description = "Create an Amplify compute role with SES send permission."
  type        = bool
  default     = true
}

# ------------------------------------------------------------
# 4. Google OAuth Authentication - Production
# ------------------------------------------------------------

variable "google_client_id" {
  description = "Google OAuth Client ID for CTI production."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = length(trimspace(var.google_client_id)) > 0
    error_message = "PROD Google OAuth Client ID must not be empty."
  }
}

variable "google_client_secret" {
  description = "Google OAuth Client Secret for CTI production."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = length(trimspace(var.google_client_secret)) > 0
    error_message = "PROD Google OAuth Client Secret must not be empty."
  }
}

# ------------------------------------------------------------
# 5. LinkedIn OpenID Connect Authentication - Production
# ------------------------------------------------------------
#
# LinkedIn application: CTI - Production
#
# Authentication uses the shared Cognito module.
#
# Credentials must come from GitHub Environment: prod.
#
# Do not store credentials in terraform.tfvars.
# ------------------------------------------------------------

variable "enable_linkedin_login" {
  description = "Enable LinkedIn OpenID Connect authentication for CTI production."
  type        = bool
  default     = false
}

variable "linkedin_client_id" {
  description = "LinkedIn Production OAuth Client ID."
  type        = string
  sensitive   = true
  nullable    = true
  default     = null

  validation {
    condition = (
      !var.enable_linkedin_login ||
      try(length(trimspace(var.linkedin_client_id)) > 0, false)
    )

    error_message = "LinkedIn Client ID is required when production LinkedIn login is enabled."
  }
}

variable "linkedin_client_secret" {
  description = "LinkedIn Production OAuth Client Secret."
  type        = string
  sensitive   = true
  nullable    = true
  default     = null

  validation {
    condition = (
      !var.enable_linkedin_login ||
      try(length(trimspace(var.linkedin_client_secret)) > 0, false)
    )

    error_message = "LinkedIn Client Secret is required when production LinkedIn login is enabled."
  }
}

# ------------------------------------------------------------
# 6. Microsoft Entra ID OpenID Connect Authentication - PROD
# ------------------------------------------------------------
#
# Microsoft application: CTI - Production
#
# Authentication uses the shared Cognito module.
#
# PROD and DEV use separate Microsoft app registrations.
#
# Client ID and Client Secret must come from
# GitHub Environment: prod.
#
# Never store Client Secrets in terraform.tfvars.
#
# Microsoft login is disabled unless explicitly enabled.
# ------------------------------------------------------------

variable "enable_microsoft_login" {
  description = "Enable Microsoft Entra ID OIDC authentication for CTI production."
  type        = bool
  default     = false
  nullable    = false
}

variable "microsoft_tenant_id" {
  description = "Microsoft Entra Directory (Tenant) ID for CTI production."
  type        = string
  default     = null

  validation {
    condition = (
      !var.enable_microsoft_login ||
      (
        var.microsoft_tenant_id != null &&
        can(regex(
          "^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$",
          var.microsoft_tenant_id
        ))
      )
    )

    error_message = "PROD Microsoft Entra Tenant ID must be a valid GUID when Microsoft login is enabled."
  }
}

variable "microsoft_client_id" {
  description = "Microsoft Entra Application Client ID for CTI production."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition = (
      !var.enable_microsoft_login ||
      (
        var.microsoft_client_id != null &&
        try(length(trimspace(var.microsoft_client_id)) > 0, false)
      )
    )

    error_message = "PROD Microsoft Client ID is required when Microsoft login is enabled."
  }
}

variable "microsoft_client_secret" {
  description = "Microsoft Entra Application Client Secret for CTI production."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition = (
      !var.enable_microsoft_login ||
      (
        var.microsoft_client_secret != null &&
        try(length(trimspace(var.microsoft_client_secret)) > 0, false)
      )
    )

    error_message = "PROD Microsoft Client Secret is required when Microsoft login is enabled."
  }
}

variable "ses_create_amplify_compute_role" {
  description = "Create an Amplify compute role for a dev Amplify app."
  type        = bool
  default     = false
}


