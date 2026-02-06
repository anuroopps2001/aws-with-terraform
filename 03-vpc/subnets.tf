resource "aws_subnet" "public" {
  for_each = local.single_az

  vpc_id            = aws_vpc.test_vpc.id
  availability_zone = each.key
  cidr_block        = "12.0.1.0/24"

  map_public_ip_on_launch = true # assign public ips to ec2 instances in these specific subnets
  tags = merge(local.tags, {
    Name_key = "public-${each.key}"
    Tier     = "Public"
  })
}


# Private subnets
resource "aws_subnet" "Private" {
  for_each = local.single_az

  vpc_id            = aws_vpc.test_vpc.id
  availability_zone = each.key
  cidr_block        = "12.0.2.0/24"
  tags = merge(local.tags,
    {
      Name_key = "public-${each.key}",
      Tier     = "Public"
  })
}