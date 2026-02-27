resource "aws_sqs_queue" "my_terraform_queue" {
  name                      = var.queue_name
  delay_seconds             = 0
  max_message_size          = 2048
  message_retention_seconds = 86400
  visibility_timeout_seconds = 30

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.my_terraform_queue_dld.arn
    maxReceiveCount     = 3
  })

  tags = {
    Environment = "demo"
  }
}
#Trigger lambda on message sent to SQS
resource "aws_lambda_event_source_mapping" "name" {
  batch_size = 1
  event_source_arn = aws_sqs_queue.my_terraform_queue.arn
  enabled = true
  function_name = aws_lambda_function.consumer_lambda.arn
}

# Dead letter queue
resource "aws_sqs_queue" "my_terraform_queue_dld" {
  name                      = var.dql_queue_name
  delay_seconds             = 0
  max_message_size          = 2048
  message_retention_seconds = 86400
  receive_wait_time_seconds = 10

  tags = {
    Environment = "demo"
  }
}

resource "aws_sqs_queue_redrive_allow_policy" "terraform_queue_redrive_allow_policy" {
  queue_url = aws_sqs_queue.my_terraform_queue_dld.id

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue",
    sourceQueueArns   = [aws_sqs_queue.my_terraform_queue.arn]
  })
}