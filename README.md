## Event Driven Order Management System

An event-driven, serverless order management system built with AWS services (API Gateway, Lambda, DynamoDB, SQS, SNS and S3), provisioned with Terraform. Orders are placed through a REST API, queued in SQS for asynchronous processing and fanned out through SNS to notification and analytics queues. A Jenkins CI/CD pipeline automates testing, building and deployment.

Least Privilege IAM is implemented across the infrastructure to enforce security by ensuring that each service and resource has only the minimum permissions necessary to access specific resources and perform authorized actions.

## Architecture

![Architecture diagram](docs/architecture.png)

## Endpoints

| Method | Endpoint          | Description                                                                                                                                                                          |
| ------ | ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `GET`  | `/products`       | List all products                                                                                                                                                                    |
| `GET`  | `/products/{id}`  | Get a single product by ID                                                                                                                                                           |
| `POST` | `/products`       | Create a product (`name`, `price`, `stock`, optional `category`, which defaults to `General`)                                                                                        |
| `POST` | `/customers`      | Register a customer (`name`, `email`, optional `city`)                                                                                                                               |
| `GET`  | `/customers/{id}` | Get a single customer by ID                                                                                                                                                          |
| `POST` | `/orders`         | Place an order (`customer_id`, `items: [{product_id, quantity}]`). It checks the customer and stock, saves the order as `PENDING` and sends it to the SQS order queue for processing |
| `GET`  | `/orders/{id}`    | Get a single order by ID, including its status (`PENDING` or `CONFIRMED`)                                                                                                            |

## Start up

Locally:

```bash
docker compose up

#access website
http://localhost:4566/order-system-website/orders.html
```

![Frontend display](docs/frontend_display.png)

Replace `provider.tf` with configuration below for aws cloud deployment:

```tf
#provider.tf
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = ">= 1.5.0"
}

provider "aws" {
  region = "us-east-1"
}
```
