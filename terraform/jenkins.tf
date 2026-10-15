data "aws_ami" "jenkins" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "jenkins" {
  lifecycle {
    ignore_changes = [ami]
  }
    
  ami                  = data.aws_ami.jenkins.id
  instance_type        = var.jenkins_instance_type
  key_name             = "devops-jenkins-key"
  iam_instance_profile = aws_iam_instance_profile.jenkins.name
  user_data            = file("${path.module}/jenkins-user-data.sh")

  subnet_id                   = aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.jenkins.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name    = "devops-challenge-jenkins"
    Project = "devops-code-challenge1"
  }
}

resource "aws_eip" "jenkins" {
  domain   = "vpc"
  instance = aws_instance.jenkins.id

  tags = {
    Name    = "devops-challenge-jenkins-eip"
    Project = "devops-code-challenge1"
  }
}