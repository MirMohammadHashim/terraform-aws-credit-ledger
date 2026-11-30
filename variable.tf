variable "project" {
  description = "Project name, used as a prefix for resources"
  type        = string
  default     = "creditbook"
}

variable "environment" {
  description = "dev or prod"
  type        = string
  default     = "dev"
}