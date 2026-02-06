# Structing custom policy based on requirements
data "aws_iam_policy_document" "s3_full_access" {
  statement {

    sid = "AllowS3FullAccess"
    effect = "Allow"
    actions = ["s3:*"]  # allowing all actions s3 resources
    resources = ["*"]   # allowing permissions on all buckets
  }
}

# Create a custom policy and reference JSON output fron above data block
resource "aws_iam_policy" "s3_full_access" {
  name = "test-user-s3-access"
  policy = data.aws_iam_policy_document.s3_full_access.json
}


# Create user
resource "aws_iam_user" "first_user" {
  name = "test-user"
  force_destroy = true
}

# Create a login profile to enable console access and a password
resource "aws_iam_user_login_profile" "user_login_profile" {
  user = aws_iam_user.first_user.name
  password_length = 8
  password_reset_required = true

  lifecycle {
    ignore_changes = [  # after creating login_profile once, terraform will ignore changes to below fields 
      password_length,
      password_reset_required
     ]
  }
}
# Attach the policy to the usrs
resource "aws_iam_user_policy_attachment" "first_user_policy_attach" {
  user = aws_iam_user.first_user.name
  policy_arn = aws_iam_policy.s3_full_access.arn
}
