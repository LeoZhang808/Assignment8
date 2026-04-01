# ---------------------------------------------------------------------------
# Monitoring stack: Prometheus + Grafana on a single EC2 in the private subnet
# ---------------------------------------------------------------------------

# --- Security group for the monitoring instance ---

resource "aws_security_group" "monitoring" {
  name_prefix = "monitoring-"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  ingress {
    description = "Prometheus UI"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = [module.vpc.vpc_cidr_block]
  }

  ingress {
    description = "Grafana UI"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [module.vpc.vpc_cidr_block]
  }

  ingress {
    description = "Node Exporter"
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp"
    cidr_blocks = [module.vpc.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Allow the monitoring instance to scrape node_exporter on private instances
resource "aws_security_group_rule" "private_node_exporter" {
  type                     = "ingress"
  from_port                = 9100
  to_port                  = 9100
  protocol                 = "tcp"
  security_group_id        = aws_security_group.private.id
  source_security_group_id = aws_security_group.monitoring.id
}

# Allow the monitoring instance to scrape node_exporter on the bastion
resource "aws_security_group_rule" "bastion_node_exporter" {
  type                     = "ingress"
  from_port                = 9100
  to_port                  = 9100
  protocol                 = "tcp"
  security_group_id        = aws_security_group.bastion.id
  source_security_group_id = aws_security_group.monitoring.id
}

# --- Monitoring EC2 instance (Prometheus + Grafana via Docker) ---

resource "aws_instance" "monitoring" {
  ami                    = var.ami_id
  instance_type          = "t2.micro"
  subnet_id              = module.vpc.private_subnets[0]
  vpc_security_group_ids = [aws_security_group.monitoring.id]
  key_name               = var.key_name
  tags                   = { Name = "monitoring" }

  user_data = templatefile("${path.module}/templates/monitoring-userdata.sh.tpl", {
    private_targets = [for i, ip in aws_instance.private[*].private_ip : {
      address = "${ip}:9100"
      name    = "private-${i + 1}"
    }]
    bastion_ip = aws_instance.bastion.private_ip
  })
}
