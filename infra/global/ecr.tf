resource "aws_ecr_repository" "app" {
  name = var.ecr_repository_name

  # Тег нельзя перезаписать: a1b2c3… всегда означает один и тот же образ.
  # Поэтому тег `latest` больше не используем — только хэш коммита.
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true # проверка образа на известные уязвимости при каждом push
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  # Учебный проект: разрешаем `terraform destroy` удалить репозиторий вместе с образами.
  # В продакшене ставят false, чтобы случайно не потерять образы.
  force_delete = true
}

# Храним только последние N образов, старые удаляются — не платим за мусор.
resource "aws_ecr_lifecycle_policy" "app" {
  repository = aws_ecr_repository.app.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last ${var.ecr_keep_images} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = var.ecr_keep_images
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
