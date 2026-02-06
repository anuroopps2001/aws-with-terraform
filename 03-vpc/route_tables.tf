resource "aws_route_table" "public" {
  for_each = local.single_az

  vpc_id = aws_vpc.test_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    # provides connection to the internet
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(local.tags, {
    Name_key = "public-rt"
  })
}

# Associate public subnet to the route table
resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public # Because, aws_subnet.public are created with map

  # If you need a resource attribute → use each.value
  # If you need a map key or name → use each.key
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public[each.key].id
}

