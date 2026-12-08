data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

//each lambda may only write to its own log group (Lambda creates it on first run)
locals {
  log_group_prefix          = "arn:aws:logs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda"
  core_log_group            = "${local.log_group_prefix}/core_lambda_container_function"
  order_processor_log_group = "${local.log_group_prefix}/order_processor_lambda_container_function"
}

//core lambda (API): read/write tables, send new orders to the order queue
resource "aws_iam_role" "core_lambda" {
  name               = "core_lambda_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

data "aws_iam_policy_document" "core_lambda" {
  statement {
    sid     = "ReadWriteTables"
    actions = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:Scan"]
    resources = [
      aws_dynamodb_table.products.arn,
      aws_dynamodb_table.customers.arn,
      aws_dynamodb_table.orders.arn,
    ]
  }

  statement {
    sid       = "SendToOrderQueue"
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.order_queue.arn]
  }

  statement {
    sid       = "CreateOwnLogGroup"
    actions   = ["logs:CreateLogGroup"]
    resources = [local.core_log_group]
  }

  statement {
    sid       = "WriteOwnLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${local.core_log_group}:*"]
  }
}

resource "aws_iam_role_policy" "core_lambda" {
  name   = "core_lambda_policy"
  role   = aws_iam_role.core_lambda.id
  policy = data.aws_iam_policy_document.core_lambda.json
}

//order processor lambda: consume the order queue, confirm orders, publish to SNS
resource "aws_iam_role" "order_processor" {
  name               = "order_processor_lambda_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

data "aws_iam_policy_document" "order_processor" {
  statement {
    sid       = "ReadUpdateOrders"
    actions   = ["dynamodb:GetItem", "dynamodb:UpdateItem"]
    resources = [aws_dynamodb_table.orders.arn]
  }

  statement {
    sid       = "ConsumeOrderQueue"
    actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
    resources = [aws_sqs_queue.order_queue.arn]
  }

  statement {
    sid       = "PublishOrderEvents"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.new_order.arn]
  }

  statement {
    sid       = "CreateOwnLogGroup"
    actions   = ["logs:CreateLogGroup"]
    resources = [local.order_processor_log_group]
  }

  statement {
    sid       = "WriteOwnLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${local.order_processor_log_group}:*"]
  }
}

resource "aws_iam_role_policy" "order_processor" {
  name   = "order_processor_lambda_policy"
  role   = aws_iam_role.order_processor.id
  policy = data.aws_iam_policy_document.order_processor.json
}
