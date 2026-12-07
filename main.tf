resource "aws_instance" "terraform_demo" {
  ami                    = data.aws_ami.joindevops.id
  instance_type          = "t3.micro"
  subnet_id              = "subnet-03ace927eb2d5a4b1"
  associate_public_ip_address = true
  vpc_security_group_ids = [aws_security_group.allow_docker.id]

  user_data = templatefile("${path.module}/docker.sh.tftpl", {
    partition_number = 4
    extend_size      = 30
  })

  root_block_device {
    volume_size = 50
    volume_type = "gp3"
    tags = {
      Name        = "docker"
      Project     = "roboshop"
      Environment = "dev"
    }
  }

  tags = {
    Name        = "docker"
    Project     = "roboshop"
    Environment = "dev"
  }
}

# Creates in default VPC (vpc-05df54baa5f6895e7)
resource "aws_security_group" "allow_docker" {
  name        = "allow_terraform"
  description = "Allow TLS inbound traffic and all outbound traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${chomp(data.http.my_public_ip.response_body)}/32"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "allow-docker"
    Project     = "roboshop"
    Environment = "dev"
  }
}