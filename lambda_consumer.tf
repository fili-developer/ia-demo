data "aws_iam_policy_document" "assume_role" {
  statement {
    sid = "1"

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "lambda_permission" {

  statement {

    sid = "pollFromSQS"

    actions = [
      "sqs:ChangeMessageVisibility",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:ReceiveMessage"
    ]

    resources = [aws_sqs_queue.my_terraform_queue.arn]
  }
  statement {

    sid = "WriteToDynamoDB"

    actions = [
      "dynamodb:*"
    ]

    resources = [aws_dynamodb_table.basic-dynamodb-table.arn]
  }
  statement {

    sid    = "logs"
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["arn:aws:logs:*:*:*"]
  }
}

resource "aws_iam_role" "iam_for_lambda" {
  name               = var.iam_lamba_consumer_role
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_policy" "lambda_permissions" {
  policy = data.aws_iam_policy_document.lambda_permission.json
}

resource "aws_iam_role_policy_attachment" "lambda_permissions" {
  policy_arn = aws_iam_policy.lambda_permissions.arn
  role       = aws_iam_role.iam_for_lambda.name
}

resource "aws_lambda_function" "consumer_lambda" {
  # If the file is not in the current working directory you will need to include a
  # path.module in the filename.
  s3_bucket     = "repo-src-east-1"
  s3_key        = "lambdas/lambda-consumer.zip"
  function_name = var.lambda_consumer_name
  role          = aws_iam_role.iam_for_lambda.arn
  handler       = "index.handler"

  runtime = "nodejs24.x"

  #Dependency mapped so that policies are attached to roles before role attached to lambda
  depends_on = [aws_iam_role_policy_attachment.lambda_permissions]

  environment {
    variables = {
      TABLE_NAME = var.dynamo_table_name
      SQS_URL    = aws_sqs_queue.my_terraform_queue.url
    }
  }
}
