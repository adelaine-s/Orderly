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



