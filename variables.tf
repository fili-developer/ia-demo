variable "lambda_consumer_name" {
  type        = string
  description = "Name for the consumer lambda"
  default     = "consumer_terraform"
}

variable "lambda_producer_name" {
  type        = string
  description = "Name for the producer lambda"
  default     = "producer_terraform"
}

variable "iam_lamba_consumer_role" {
  type        = string
  description = "Name for the role attached to lambda consumer"
  default     = "iam_for_consumer_lambda"
}

variable "iam_lamba_producer_role" {
  type        = string
  description = "Name for the role attached to lambda producer"
  default     = "iam_for_producer_lambda"
}

variable "dynamo_table_name" {
  type        = string
  description = "Name for the DynamoDB table"
  default     = "dynamo_table_terraform"
}

variable "queue_name" {
  type        = string
  description = "Name for the queue"
  default     = "queue_terraform"
}

variable "dql_queue_name" {
  type        = string
  description = "Name for the DLQ queue"
  default     = "dlq_queue_terraform"
}

variable "api_gw_name" {
  type        = string
  description = "Name for the API GW"
  default     = "demo-terraform"
}

variable "myregion" {
  type        = string
  description = "Region"
  default     = "us-east-1"
}

variable "accountId" {
  type        = string
  description = "Account"
  default     = "058264186672"
}
