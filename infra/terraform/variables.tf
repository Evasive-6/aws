# Input variables for Terraform

variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "production"
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "cloud-app"
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "cloud-deployment-app"
}

variable "docker_image_uri" {
  description = "Docker image URI for the application"
  type        = string
  default     = "cloud-app:latest"
}

variable "container_port" {
  description = "Port exposed by the container"
  type        = number
  default     = 5000
}

variable "container_memory" {
  description = "Memory allocated to container (MB)"
  type        = number
  default     = 512
}

variable "container_cpu" {
  description = "CPU units allocated to container"
  type        = string
  default     = "256"
}

variable "desired_count" {
  description = "Desired number of task replicas"
  type        = number
  default     = 2
}

variable "enable_auto_scaling" {
  description = "Enable auto scaling for the application"
  type        = bool
  default     = true
}

variable "min_capacity" {
  description = "Minimum number of tasks for auto scaling"
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum number of tasks for auto scaling"
  type        = number
  default     = 4
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Project     = "Cloud Deployment"
    ManagedBy   = "Terraform"
    Environment = "production"
  }
}
