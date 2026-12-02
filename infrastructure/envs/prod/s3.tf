
data "aws_caller_identity" "s3" {}

module "app_storage" {
  source = "../../modules/s3"

  bucket_name = "cti-app-storage-prod-${data.aws_caller_identity.s3.account_id}"

  environment        = "prod"
  versioning_enabled = false

  lifecycle_rules = {
    investor_reports = {
      prefix          = "investor-reports/generated/"
      expiration_days = 60
    }

    sector_reports = {
      prefix          = "sector-reports/generated/"
      expiration_days = 60
    }

    company_reports = {
      prefix          = "company-reports/generated/"
      expiration_days = 60
    }

    research_reports = {
      prefix          = "research-reports/generated/"
      expiration_days = 60
    }

    analytics_exports = {
      prefix          = "analytics-exports/"
      expiration_days = 60
    }
  }

  tags = {
    Project   = "CanadaTechIntelligence"
    Component = "ApplicationStorage"
    Purpose   = "PrivateReportsAndExports"
  }
}

output "app_storage_bucket_name" {
  value = module.app_storage.bucket_name
}

output "app_storage_bucket_arn" {
  value = module.app_storage.bucket_arn
}
