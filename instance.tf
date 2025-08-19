resource "aws_instance" "web" {
  ami           = "ami-042b4708b1d05f512"  # Ubuntu AMI (update if needed)
  instance_type = "t3.micro"
  key_name      = aws_key_pair.deployer.key_name
  security_groups = [aws_security_group.web_sg.name]

  user_data = file("${path.root}/user_data.sh")

  tags = {
    Name = "StaticWebServer"
  }
}