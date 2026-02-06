output "users" {
  value = aws_iam_user.first_user.name
}

output "group" {
  value = aws_iam_group.demo_group.name
}

output "iam_user_onboarding" {
  value = {
    userName = aws_iam_user.first_user.name
    loginURL = "https://${data.aws_caller_identity.current.account_id}.signin.aws.amazon.com/console"
  }
  sensitive = true
}