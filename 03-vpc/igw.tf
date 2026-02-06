resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.test_vpc.id # attaching RT to VPC

  tags = local.tags
}