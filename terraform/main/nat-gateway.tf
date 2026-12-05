
# Elastic IP for NAT Gateway
# EIP Mean Static IPv4 Address from AWS
# NAT Gateway Use This Static IP To Connect With Internet

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name    = "online-boutique-nat-eip"
    Project = "Online Boutique"
  }
}

# NAT Gateway
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_a.id

  tags = {
    Name    = "online-boutique-nat"
    Project = "Online Boutique"
  }

  depends_on = [aws_internet_gateway.main]
}
