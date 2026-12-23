data "aws_iam_policy_document" "queue" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.terraform_queue.arn]
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [var.arn_s3]
    }
  }
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = var.id_s3

  queue {
    queue_arn = aws_sqs_queue.terraform_queue.arn
    events    = ["s3:ObjectCreated:*"]
  }
  depends_on = [aws_sqs_queue_policy.policy]
}

resource "aws_sqs_queue" "terraform_queue" {
  name                      = "${var.project}-${var.environment}-queue"
  kms_master_key_id         = var.id_kms
  message_retention_seconds = 86400
  receive_wait_time_seconds = 10
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.terraform_queue_deadletter.arn
    maxReceiveCount     = 3
  })
  tags = {
    Project     = var.project
    ManagedBy   = "terraform"
    Environment = var.environment
  }
}

resource "aws_sqs_queue_policy" "policy" {
  queue_url = aws_sqs_queue.terraform_queue.url
  policy    = data.aws_iam_policy_document.queue.json
}

resource "aws_sqs_queue" "terraform_queue_deadletter" {
  name              = "${var.project}-${var.environment}-deadletter-queue"
  kms_master_key_id = var.id_kms
  tags = {
    Project     = var.project
    ManagedBy   = "terraform"
    Environment = var.environment
  }
}

resource "aws_sqs_queue_redrive_allow_policy" "terraform_queue_redrive_allow_policy" {
  queue_url = aws_sqs_queue.terraform_queue_deadletter.id

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue",
    sourceQueueArns   = [aws_sqs_queue.terraform_queue.arn]
  })
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "policy" {
  statement {
    sid       = "SQS"
    effect    = "Allow"
    resources = [aws_sqs_queue.terraform_queue.arn]
    actions = ["sqs:ReceiveMessage",
      "sqs:DeleteMessage",
    "sqs:GetQueueAttributes"]
  }
  statement {
    sid       = "DynamoDB"
    effect    = "Allow"
    actions   = ["dynamodb:PutItem"]
    resources = [var.arn_dynamodb]
  }
  statement {
    sid       = "KMSDecrypt"
    effect    = "Allow"
    actions   = ["kms:Decrypt"]
    resources = [var.arn_kms]
  }
}

resource "aws_iam_role_policy_attachment" "attachment" {
  role       = aws_iam_role.role_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "policy" {
  role   = aws_iam_role.role_lambda.id
  policy = data.aws_iam_policy_document.policy.json
}

resource "aws_iam_role" "role_lambda" {
  name               = "${var.project}-${var.environment}-role-lambda"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags = {
    Project     = var.project
    ManagedBy   = "terraform"
    Environment = var.environment
  }
}

data "archive_file" "zip" {
  type        = "zip"
  source_file = "${path.module}/../../../app/worker/lambda_function.py"
  output_path = "${path.module}/lambda/function.zip"
}

resource "aws_lambda_function" "lambda" {
  filename         = data.archive_file.zip.output_path
  function_name    = "${var.project}-${var.environment}-lambda"
  role             = aws_iam_role.role_lambda.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
  memory_size      = 1024
  timeout          = 30
  source_code_hash = data.archive_file.zip.output_base64sha256
  environment {
    variables = {
      DYNAMODB_TABLE = var.name_dynamodbtable
    }
  }

  tags = {
    Project     = var.project
    ManagedBy   = "terraform"
    Environment = var.environment
  }
}


resource "aws_lambda_event_source_mapping" "source_mapping" {
  event_source_arn = aws_sqs_queue.terraform_queue.arn
  function_name    = aws_lambda_function.lambda.arn
  depends_on       = [aws_iam_role_policy.policy]
}
