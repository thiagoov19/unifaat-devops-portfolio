output "users" {
  description = "IAM users criados"
  value = {
    juliana = aws_iam_user.juliana.name
    rafael  = aws_iam_user.rafael.name
    lucas   = aws_iam_user.lucas.name
  }
}

output "groups" {
  description = "IAM groups criados"
  value = {
    developers   = aws_iam_group.developers.name
    platform_eng = aws_iam_group.platform_eng.name
  }
}

output "policy_arns" {
  description = "ARNs das policies customizadas"
  value = {
    s3_read          = aws_iam_policy.s3_read.arn
    ec2_s3_full      = aws_iam_policy.ec2_s3_full.arn
    deny_destructive = aws_iam_policy.deny_destructive.arn
  }
}

output "ec2_role_arn" {
  description = "ARN da IAM Role para EC2"
  value       = aws_iam_role.ec2_role.arn
}

output "ec2_instance_profile" {
  description = "Nome do Instance Profile"
  value       = aws_iam_instance_profile.ec2_profile.name
}