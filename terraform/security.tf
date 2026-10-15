resource "aws_security_group" "alb" {
  name        = "devops-challenge-alb-sg"
  description = "Security group for the Application Load Balancer"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name    = "devops-challenge-alb-sg"
    Project = "devops-code-challenge1"
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  description = "Allow HTTP traffic from the internet"
}

resource "aws_vpc_security_group_egress_rule" "alb_outbound" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow outbound traffic"
}

resource "aws_security_group" "ecs" {
  name        = "devops-challenge-ecs-sg"
  description = "Security group for ECS Fargate containers"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name    = "devops-challenge-ecs-sg"
    Project = "devops-code-challenge1"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ecs_frontend" {
  security_group_id            = aws_security_group.ecs.id
  referenced_security_group_id = aws_security_group.alb.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  description = "Allow ALB traffic to React frontend"
}

resource "aws_vpc_security_group_ingress_rule" "ecs_backend" {
  security_group_id            = aws_security_group.ecs.id
  referenced_security_group_id = aws_security_group.alb.id

  from_port   = 8080
  to_port     = 8080
  ip_protocol = "tcp"

  description = "Allow ALB traffic to Express backend"
}

resource "aws_vpc_security_group_egress_rule" "ecs_outbound" {
  security_group_id = aws_security_group.ecs.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow outbound connections from ECS containers"
}

resource "aws_security_group" "jenkins" {
  name        = "devops-challenge-jenkins-sg"
  description = "Security group for Jenkins EC2 controller"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name    = "devops-challenge-jenkins-sg"
    Project = "devops-code-challenge1"
  }
}

resource "aws_vpc_security_group_ingress_rule" "jenkins_ssh" {
  security_group_id = aws_security_group.jenkins.id

  cidr_ipv4   = var.jenkins_admin_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"

  description = "Allow SSH access from administrator IP only"
}

resource "aws_vpc_security_group_egress_rule" "jenkins_outbound" {
  security_group_id = aws_security_group.jenkins.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow Jenkins outbound connections"
}