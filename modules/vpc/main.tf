locals {
  # Three tiers per AZ, each a /20 carved from the /16:
  # public (load balancers), app (EKS nodes/pods), data (RDS, Kafka).
  tiers = {
    public = { offset = 0, role_tag = "kubernetes.io/role/elb" }
    app    = { offset = 4, role_tag = "kubernetes.io/role/internal-elb" }
    data   = { offset = 8, role_tag = "" }
  }

  subnets = merge([
    for tier, cfg in local.tiers : {
      for idx, az in var.azs : "${tier}-${az}" => {
        tier     = tier
        az       = az
        cidr     = cidrsubnet(var.cidr_block, 4, cfg.offset + idx)
        role_tag = cfg.role_tag
      }
    }
  ]...)

  cluster_tag = var.cluster_name == "" ? {} : { "kubernetes.io/cluster/${var.cluster_name}" = "shared" }
}

resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, { Name = var.name, net-tier = "vpc" })
}

resource "aws_subnet" "this" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = merge(
    var.tags,
    local.cluster_tag,
    each.value.role_tag == "" ? {} : { (each.value.role_tag) = "1" },
    { Name = "${var.name}-${each.key}", net-tier = each.value.tier },
  )
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = var.name })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = "${var.name}-public", net-tier = "public" })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = "${var.name}-private", net-tier = "private" })
}

resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"
  tags   = merge(var.tags, { Name = "${var.name}-nat" })
}

resource "aws_nat_gateway" "this" {
  count         = var.enable_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.this["public-${var.azs[0]}"].id
  tags          = merge(var.tags, { Name = var.name })
}

resource "aws_route" "private_nat" {
  count                  = var.enable_nat_gateway ? 1 : 0
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[0].id
}

resource "aws_route_table_association" "this" {
  for_each = local.subnets

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = each.value.tier == "public" ? aws_route_table.public.id : aws_route_table.private.id
}

# Default SG is locked down; every workload gets its own SG.
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = "${var.name}-default-deny" })
}
