resource "aws_ecr_repository" "img_repo" {
    name = "img_repo"
    image_tag_mutability = "MUTABLE"

    image_scanning_configuration {
        scan_on_push = true
    }
}

output "ecr_repository_url" {
    value = aws_ecr_repository.img_repo.repository_url
}