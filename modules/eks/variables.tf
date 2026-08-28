variable "clustername" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "private_subnets" {
  type = list(string)
}
variable "git_terraform_role" {
  type = string
}
variable "git_app_role" {
  type = string
}
