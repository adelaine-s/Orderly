//container image function
resource "aws_lambda_function" "lambda_container" {
    function_name = "lambda_container_function"
    role = aws_iam_role.execute_lambda.arn 
    package_type = "Image"
    image_uri = "${aws_ecr_repository.img_repo.repository_url}:${var.image_tag}"

    image_config {
        command = ["app.lambda_handler"]
    }

    environment {
        variables = {
            FLOCI_ENDPOINT = "http://floci:4566"
        }
    }

    memory_size = 512
    timeout = 30 
    architectures = ["arm64"]
}





