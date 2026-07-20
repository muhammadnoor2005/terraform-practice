variable "region"              { type = string }
variable "environment"         { type = string }
variable "vpc_cidr"            { type = string }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_subnet_cidrs"{ type = list(string) }
variable "azs"                 { type = list(string) }
variable "instance_type"       { type = string }
variable "asg_min_size"        { type = number }
variable "asg_max_size"        { type = number }
variable "asg_desired_capacity"{ type = number }
variable "db_instance_class"   { type = string }
variable "db_username"         { type = string }
variable "db_password" {
  type      = string
  sensitive = true
}