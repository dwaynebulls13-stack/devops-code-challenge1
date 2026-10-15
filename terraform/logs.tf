resource "aws_cloudwatch_log_group" "frontend" {
  name              = "/ecs/devops-challenge-frontend"
  retention_in_days = 7

  tags = {
    Name    = "devops-challenge-frontend-logs"
    Project = "devops-code-challenge1"
  }
}

resource "aws_cloudwatch_log_group" "backend" {
  name              = "/ecs/devops-challenge-backend"
  retention_in_days = 7

  tags = {
    Name    = "devops-challenge-backend-logs"
    Project = "devops-code-challenge1"
  }
}