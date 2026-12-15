# --------------------------------------------------
# Lambda deployment packages
# --------------------------------------------------

data "archive_file" "receiver" {
  type        = "zip"
  source_dir  = "${path.module}/lambda/receiver"
  output_path = "${path.module}/receiver.zip"
}

data "archive_file" "analyzer" {
  type        = "zip"
  source_dir  = "${path.module}/lambda/analyzer"
  output_path = "${path.module}/analyzer.zip"
}

# --------------------------------------------------
# CloudWatch Log Groups
# --------------------------------------------------

resource "aws_cloudwatch_log_group" "receiver" {
  name              = "/aws/lambda/${var.project_name}-receiver"
  retention_in_days = 14
}

resource "aws_cloudwatch_log_group" "analyzer" {
  name              = "/aws/lambda/${var.project_name}-analyzer"
  retention_in_days = 14
}

# --------------------------------------------------
# Analyzer Lambda
# --------------------------------------------------

resource "aws_lambda_function" "analyzer" {
  function_name = "${var.project_name}-analyzer"
  role          = aws_iam_role.analyzer.arn

  runtime = "python3.12"
  handler = "index.lambda_handler"

  filename         = data.archive_file.analyzer.output_path
  source_code_hash = data.archive_file.analyzer.output_base64sha256

  timeout     = 120
  memory_size = 512

  environment {
    variables = {
      LOG_GROUP_NAME  = var.log_group_name
      BEDROCK_MODEL_ID = var.bedrock_model_id
    }
  }

  depends_on = [
    aws_iam_role_policy.analyzer,
    aws_cloudwatch_log_group.analyzer
  ]
}

# --------------------------------------------------
# Receiver Lambda
# --------------------------------------------------

resource "aws_lambda_function" "receiver" {
  function_name = "${var.project_name}-receiver"
  role          = aws_iam_role.receiver.arn

  runtime = "python3.12"
  handler = "index.lambda_handler"

  filename         = data.archive_file.receiver.output_path
  source_code_hash = data.archive_file.receiver.output_base64sha256

  timeout     = 10
  memory_size = 128

  environment {
    variables = {
      WORKER_FUNCTION_NAME = aws_lambda_function.analyzer.function_name
      WEBHOOK_SECRET       = random_password.webhook_secret.result
    }
  }

  depends_on = [
    aws_iam_role_policy.receiver,
    aws_cloudwatch_log_group.receiver
  ]
}
