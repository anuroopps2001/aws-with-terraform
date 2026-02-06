# Create a IAM user
resource "aws_iam_user" "test_user" {
  name = "test-user"
}

# Login password structure for the user
resource "aws_iam_user_login_profile" "test_user_login_profile" {
  user                    = aws_iam_user.test_user.name
  password_reset_required = true
  password_length         = 12

  lifecycle {
    # Terraform will NOT try to update these fields after creation
    # Terraform will NOT recreate the login profile just because they drift
    # It only affects Terraform behavior
    # It has nothing to do with IAM authorization
    ignore_changes = [
      password_length,
      password_reset_required
    ]
  }
}

# create a policy definition to allow to user to update the password when logged in for the first time
data "aws_iam_policy_document" "user_self_password_policy" {
  statement {
    effect = "Allow"
    actions = [
      "iam:ChangePassword",
      "iam:GetAccountPasswordPolicy"
    ]
    resources = [
      aws_iam_user.test_user.arn
    ]
  }
}

# Attach the policy defintion to an iam user
resource "aws_iam_user_policy" "allow_self_password_change" {
  user   = aws_iam_user.test_user.name
  policy = data.aws_iam_policy_document.user_self_password_policy.json
}



# Truest policy definition allowing user account to assume the role fron only Role's POV. 1. Purpose: WHO can assume the role
data "aws_iam_policy_document" "iam_user_trust_policy" {
  statement {
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_user.test_user.arn # Allowed only for specific user account
      ]
    }
    actions = ["sts:AssumeRole"] # Allowing user to assume this role
  }
}


# Allow user to assume that role. 2. Create the IAM role and attach the trust policy
resource "aws_iam_role" "ec2_list_role" {
  name               = "ec2-list-role"
  assume_role_policy = data.aws_iam_policy_document.iam_user_trust_policy.json # Answers, who actually can assume the role
}

# Policy defintion to allow user to assume a role
data "aws_iam_policy_document" "user_role_assume_polic" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    resources = [
      aws_iam_role.ec2_list_role.arn
    ]
  }
}

# Allow user to assume a role from user's POV
resource "aws_iam_user_policy" "allow_user_to_assume_role" {
  user   = aws_iam_user.test_user.name
  policy = data.aws_iam_policy_document.user_role_assume_polic.json
}


# Create a custom policy definition to list ec2 instances 3. Define the permission policy
data "aws_iam_policy_document" "ec2_list_instances" {
  statement {
    sid = "ListEC2Instances"
    actions = [
      "ec2:DescribeInstances",
      "ec2:DescribeImages",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeTags"
    ]
    effect = "Allow"
    resources = [
      "*"
    ]
  }
}

# Use the custom policy definition and Create a custom policy using above JSON permissions
resource "aws_iam_policy" "ec2_list_instances" {
  name   = "ec2-list-policy"
  policy = data.aws_iam_policy_document.ec2_list_instances.json
}

# Attach permission policy to role so that, role can role can know what operations its allowed to do once someone assumes it
resource "aws_iam_role_policy_attachment" "attach_ec2_list" { # Providing permissions to the role
  role       = aws_iam_role.ec2_list_role.name
  policy_arn = aws_iam_policy.ec2_list_instances.arn
}





