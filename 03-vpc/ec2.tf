resource "tls_private_key" "private_key" {
  algorithm = "RSA"
  rsa_bits = 4096
}

resource "aws_key_pair" "test_instance_keypair" {
  public_key = trimspace(tls_private_key.private_key.public_key_openssh)
  key_name = "test-kp"
}


# store the pem file locally
resource "local_sensitive_file" "pem_file" {
  filename = pathexpand("C:/Users/ANUROOP P S/.ssh/${aws_key_pair.test_instance_keypair.key_name}.pem")
  file_permission = "400"
  content = tls_private_key.private_key.private_key_pem
}

resource "aws_instance" "test_vpc_instance" {
  ami = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  depends_on = [aws_key_pair.test_instance_keypair]
  key_name = aws_key_pair.test_instance_keypair.key_name

  security_groups = [
    aws_security_group.allow_incoming.name
  ]
}


resource "aws_security_group" "allow_incoming" {
  name = "test-sg"
  vpc_id = aws_vpc.test_vpc.id
  tags = local.tags
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.allow_incoming.id
    from_port        = 22
    to_port          = 22
    cidr_ipv4      = "0.0.0.0/0"
    ip_protocol       = "tcp"
}
resource "aws_vpc_security_group_egress_rule" "example" {
    security_group_id = aws_security_group.allow_incoming.id
    from_port        = 0
    to_port          = 0
    cidr_ipv4      = "0.0.0.0/0"
    ip_protocol       = "-1"
}