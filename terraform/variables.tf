variable "aws_region" {
  description = "AWS region where the infrastructure will be deployed"
  type        = string
  default     = "us-east-2"
}

variable "jenkins_instance_type" {
  description = "EC2 instance type for the Jenkins controller"
  type        = string
  default     = "c7i-flex.large"
}

variable "jenkins_admin_cidr" {
  description = "Your public IP address allowed to access Jenkins and SSH"
  type        = string

  validation {
    condition     = can(cidrhost(var.jenkins_admin_cidr, 0)) && endswith(var.jenkins_admin_cidr, "/32")
    error_message = "Enter a single IPv4 address in CIDR format, such as 203.0.113.10/32."
  }
}