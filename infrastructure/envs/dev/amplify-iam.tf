
# CTI DEV - Amplify SSR Compute role

data "aws_caller_identity" "iam_current" {}
data "aws_region" "iam_current" {}

locals {
  amplify_branch_arn = (
    "arn:aws:amplify:"
    # Joined below to produce one ARN
  )
}

data "aws_iam_policy_document" "amplify_ssr_trust" {
  statement {
    sid     = "AllowAmplifySSR"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["amplify.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.iam_current.account_id]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values = [
        "arn:aws:amplify:${data.aws_region.iam_current.name}:${data.aws_caller_identity.iam_current.account_id}:apps/${var.amplify_app_id}/branches/develop"
      ]
    }
  }
}

data "aws_iam_policy_document" "report_storage_access" {
  statement {
    sid    = "WriteGeneratedReports"
    effect = "Allow"

    actions = [
      "s3:PutObject"
    ]

    resources = [
      "${module.app_storage.bucket_arn}/investor-reports/generated/*",
      "${module.app_storage.bucket_arn}/sector-reports/generated/*",
      "${module.app_storage.bucket_arn}/company-reports/generated/*",
      "${module.app_storage.bucket_arn}/research-reports/generated/*",
      "${module.app_storage.bucket_arn}/analytics-exports/*"
    ]
  }

  statement {
    sid    = "ReadGeneratedReports"
    effect = "Allow"

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${module.app_storage.bucket_arn}/investor-reports/generated/*",
      "${module.app_storage.bucket_arn}/sector-reports/generated/*",
      "${module.app_storage.bucket_arn}/company-reports/generated/*",
      "${module.app_storage.bucket_arn}/research-reports/generated/*",
      "${module.app_storage.bucket_arn}/analytics-exports/*"
    ]
  }
}

module "amplify_ssr_role" {
  source = "../../modules/iam-role"

  role_name   = "cti-amplify-ssr-storage-dev"
  description = "CTI DEV Amplify SSR report storage access"

  trust_policy_json = (
    data.aws_iam_policy_document.amplify_ssr_trust.json
  )

  inline_policy_json = (
    data.aws_iam_policy_document.report_storage_access.json
  )

  tags = {
    Project     = "CanadaTechIntelligence"
    Environment = "dev"
    Component   = "ApplicationStorage"
  }
}

output "amplify_ssr_storage_role_arn" {
  value = module.amplify_ssr_role.role_arn
}
