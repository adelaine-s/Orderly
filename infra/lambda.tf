//core lambda
resource "aws_lambda_function" "core_lambda_container" {
    function_name = "core_lambda_container_function"
    role = aws_iam_role.execute_lambda.arn 
    package_type = "Image"
    image_uri = "${aws_ecr_repository.img_repo.repository_url}:core-${var.image_tag}"

    image_config {
        command = ["app.lambda_handler"]
    }

    environment {
        variables = {
            FLOCI_ENDPOINT = "http://floci:4566"
            ORDER_QUEUE_URL = aws_sqs_queue.order_queue.url
        }
    }

    memory_size = 512
    timeout = 30 
    architectures = ["arm64"]
}

//order-processor lambda
resource "aws_lambda_function" "order_processor_lambda_container" {
    function_name = "order_processor_lambda_container_function"
    role = aws_iam_role.execute_lambda.arn 
    package_type = "Image"
    image_uri = "${aws_ecr_repository.img_repo.repository_url}:order-processor-${var.image_tag}"

    image_config {
        command = ["app.lambda_handler"]
    }

    environment {
        variables = {
            FLOCI_ENDPOINT = "http://floci:4566"
            SNS_TOPIC_ARN = aws_sns_topic.new_order.arn
        }
    }

    memory_size = 512
    timeout = 30 
    architectures = ["arm64"]
}



