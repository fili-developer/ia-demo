data "aws_iam_policy_document" "assume_role_producer" {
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

data "aws_iam_policy_document" "lambda_permission_producer" {

  statement {

    sid    = "produceMessage"
    effect = "Allow"

    actions = [
      "sqs:*",
    ]

    resources = [aws_sqs_queue.my_terraform_queue.arn]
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

resource "aws_iam_role" "iam_for_lambda_producer" {
  name               = var.iam_lamba_producer_role
  assume_role_policy = data.aws_iam_policy_document.assume_role_producer.json
}

resource "aws_iam_policy" "lambda_permissions_producer" {
  policy = data.aws_iam_policy_document.lambda_permission_producer.json
}

resource "aws_iam_role_policy_attachment" "lambda_permissions_producer" {
  policy_arn = aws_iam_policy.lambda_permissions_producer.arn
  role       = aws_iam_role.iam_for_lambda_producer.name
}

resource "aws_lambda_function" "producer_lambda" {
  # If the file is not in the current working directory you will need to include a
  # path.module in the filename.
  s3_bucket     = "repo-src-east-1"
  s3_key        = "lambdas/lambda-producer.zip"
  function_name = var.lambda_producer_name
  role          = aws_iam_role.iam_for_lambda_producer.arn
  handler       = "index.handler"

  runtime = "nodejs24.x"

  #Dependency mapped so that policies are attached to roles before role attached to lambda
  depends_on = [aws_iam_role_policy_attachment.lambda_permissions]

  environment {
    variables = {
      SQS_URL = aws_sqs_queue.my_terraform_queue.url
    }
  }
}
