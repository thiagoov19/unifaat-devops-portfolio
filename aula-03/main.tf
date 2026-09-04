locals {
  common_tags = {
    Project     = var.project_name
    ManagedBy   = "Terraform"
    Aluno       = var.aluno
    RA          = var.ra
    Disciplina  = var.disciplina
    Aula        = var.aula
    Environment = var.environment
  }
}

resource "aws_iam_group" "developers" {
  name = "${var.ra}-technova-developers"
}

resource "aws_iam_group" "platform_eng" {
  name = "${var.ra}-technova-platform-eng"
}

resource "aws_iam_user" "juliana" {
  name = "${var.ra}-juliana-dev"
  tags = local.common_tags
}

resource "aws_iam_user" "rafael" {
  name = "${var.ra}-rafael-platform"
  tags = local.common_tags
}

resource "aws_iam_user" "lucas" {
  name = "${var.ra}-lucas-intern"
  tags = local.common_tags
}

resource "aws_iam_group_membership" "developers" {
  name = "${var.ra}-developers-membership"

  users = [
    aws_iam_user.juliana.name,
    aws_iam_user.rafael.name,
    aws_iam_user.lucas.name
  ]

  group = aws_iam_group.developers.name
}

resource "aws_iam_group_membership" "platform_eng" {
  name = "${var.ra}-platform-eng-membership"

  users = [
    aws_iam_user.rafael.name
  ]

  group = aws_iam_group.platform_eng.name
}