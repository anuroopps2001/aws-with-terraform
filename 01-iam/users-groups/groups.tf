# Define a group
resource "aws_iam_group" "demo_group" {
  name = "demo-group"
}

# Add the user to the group
resource "aws_iam_user_group_membership" "demo_group" {
  user = aws_iam_user.first_user.name
  groups = [
    aws_iam_group.demo_group.name
  ]
}


# Attach a policy to an group
resource "aws_iam_group_policy_attachment" "demo_group_attach" {
  group = aws_iam_group.demo_group.name
  policy_arn = aws_iam_policy.s3_full_access.arn
}