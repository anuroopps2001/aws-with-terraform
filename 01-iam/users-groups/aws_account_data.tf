# Get the details of the current user account managing AWS using terraform
data "aws_caller_identity" "current" {}