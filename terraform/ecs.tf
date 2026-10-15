resource "aws_ecs_cluster" "main" {
  name = "devops-challenge-cluster"

  setting {
    name  = "containerInsights"
    value = "disabled"
  }

  tags = {
    Name    = "devops-challenge-cluster"
    Project = "devops-code-challenge1"
  }
}