resource "aws_iam_user" "users" {
  for_each = { for user in local.users: user.first_name => user }

  name = lower("${substr(each.value.first_name, 0, 1)}${each.value.last_name}")
  path = "/users/"
  tags = {
    "DisplayName" = "${each.value.first_name} ${each.value.last_name}"
    "Department" = each.value.department
    "JobTitle" = each.value.Job_title
  }
}

resource "aws_iam_user_login_profile" "name" {
  for_each = aws_iam_user.users

  user = each.value.name
  password_reset_required = true

  lifecycle {
    ignore_changes = [ password_reset_required, password_length ]
  }
}


resource "aws_iam_group" "managers" {
  name = "Managers"
  path = "/groups/"
}

resource "aws_iam_group_membership" "managers_members" {
  name = "Managers-members"
  group = aws_iam_group.managers.name
  users = [for user in aws_iam_user.users: user.name if user.tags["Department"] == "Managers"]
}

resource "aws_iam_group" "engineers" {
  name = "Engineers"
  path = "/groups/"
}

resource "aws_iam_group_membership" "engineers_members" {
  name = "Engineers-members"
  group = aws_iam_group.engineers.name
  users = [for user in aws_iam_user.users: user.name if user.tags["Department"] == "Engineers"]
}


resource "aws_iam_group" "education" {
  name = "Education"
  path = "/groups/"
}

resource "aws_iam_group_membership" "education_members" {
  name = "Education-members"
  group = aws_iam_group.education.name
  users = [for user in aws_iam_user.users: user.name if user.tags["Department"] == "Education"]
}



