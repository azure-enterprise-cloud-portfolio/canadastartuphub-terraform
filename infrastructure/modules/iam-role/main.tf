
resource "aws_iam_role" "this" {
  name                 = var.role_name
  description          = var.description
  assume_role_policy   = var.trust_policy_json
  max_session_duration = var.max_session_duration
  permissions_boundary = var.permissions_boundary_arn

  tags = merge(var.tags, {
    Name      = var.role_name
    ManagedBy = "Terraform"
  })
}

# Optional AWS-managed or customer-managed policies
resource "aws_iam_role_policy_attachment" "this" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

# Optional inline policy
resource "aws_iam_role_policy" "this" {
  count = var.inline_policy_json == null ? 0 : 1

  name   = "${var.role_name}-access"
  role   = aws_iam_role.this.id
  policy = var.inline_policy_json
}
