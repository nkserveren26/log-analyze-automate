variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "project_name" {
  description = "Resource name prefix"
  type        = string
  default     = "backlog-log-analyzer"
}

variable "log_group_name" {
  description = "CloudWatch Logs group to analyze"
  type        = string
  default     = "/aws/lambda/error-generator-kn"
}

variable "bedrock_model_id" {
  description = "Bedrock model ID"
  type        = string
  default     = "amazon.nova-lite-v1:0"
}
