
data "aws_caller_identity" "iam_current" {}
data "aws_region" "iam_current" {}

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
        "arn:aws:amplify:${data.aws_region.iam_current.name}:${data.aws_caller_identity.iam_current.account_id}:apps/${var.amplify_app_id}/branches/main"
      ]
    }
  }
}

data "aws_iam_policy_document" "report_storage_access" {
  statement {
    sid    = "ReadWriteGeneratedReports"
    effect = "Allow"

    actions = [
      "s3:GetObject",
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
}

module "amplify_ssr_role" {
  source = "../../modules/iam-role"

  role_name   = "cti-amplify-ssr-storage-prod"
  description = "CTI PROD Amplify SSR report storage access"

  trust_policy_json = (
    data.aws_iam_policy_document.amplify_ssr_trust.json
  )

  inline_policy_json = (
    data.aws_iam_policy_document.report_storage_access.json
  )

  tags = {
    Project     = "CanadaTechIntelligence"
    Environment = "prod"
    Component   = "ApplicationStorage"
  }
}

output "amplify_ssr_storage_role_arn" {
  value = module.amplify_ssr_role.role_arn
}
