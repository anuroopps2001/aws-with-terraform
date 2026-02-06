locals {
  selected_azs = data.aws_availability_zones.available.names[0]

  single_az = {
    (local.selected_azs) = 0 # map creation on single Key-Value pair
  }

  tags = {
    ManagedBy = "terraform"
    Name      = "test_vpc"
  }
}