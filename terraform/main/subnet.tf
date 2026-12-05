
# Public Subnet - Availability Zone A
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-central-1a"
  map_public_ip_on_launch = true

  tags = {
    Name                     = "online-boutique-public-a"
    Project                  = "Online Boutique"
    Type                     = "Public"
    "kubernetes.io/role/elb" = "1"
  }
}

# Public Subnet - Availability Zone B
resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "eu-central-1b"
  map_public_ip_on_launch = true

  tags = {
    Name                     = "online-boutique-public-b"
    Project                  = "Online Boutique"
    Type                     = "Public"
    "kubernetes.io/role/elb" = "1"
  }
}

# Private Subnet - Availability Zone A
resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "eu-central-1a"

  tags = {
    Name                              = "online-boutique-private-a"
    Project                           = "Online Boutique"
    Type                              = "Private"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

# Private Subnet - Availability Zone B
resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "eu-central-1b"

  tags = {
    Name                              = "online-boutique-private-b"
    Project                           = "Online Boutique"
    Type                              = "Private"
    "kubernetes.io/role/internal-elb" = "1"
  }
}
