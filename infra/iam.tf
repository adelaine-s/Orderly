data "aws_iam_policy_document" "assume_role" {
    statement {
        effect = "Allow"

        principals {
            type = "Service"
            identifiers = ["lambda.amazonaws.com"]
        }

        actions = ["sts:AssumeRole"]
    }
}

//creates the role
resource "aws_iam_role" "execute_lambda" {
    name = "lambda_execution_role"
    assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

//lambda permission to reach from sqs
resource "aws_iam_role_policy_attachment" "lambda_sqs" {
  role       = aws_iam_role.execute_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaSQSQueueExecutionRole"
}
