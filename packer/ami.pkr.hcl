packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "region" {
  default = "us-east-1"
}

variable "ssh_public_key" {
  description = "Your SSH public key to bake into the AMI"
}

source "amazon-ebs" "amazon-linux" {
  ami_name      = "custom-docker-ami-{{timestamp}}"
  instance_type = "t2.micro"
  region        = var.region

  source_ami_filter {
    filters = {
      name                = "al2023-ami-*-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["amazon"]
  }

  ssh_username = "ec2-user"
}

build {
  sources = ["source.amazon-ebs.amazon-linux"]

  provisioner "shell" {
    inline = [
      "sudo dnf update -y",
      "sudo dnf install -y docker",
      "sudo systemctl enable docker",
      "sudo systemctl start docker",
      "sudo usermod -aG docker ec2-user",

      # Install Prometheus node_exporter for system metrics
      "curl -LO https://github.com/prometheus/node_exporter/releases/download/v1.8.2/node_exporter-1.8.2.linux-amd64.tar.gz",
      "tar xzf node_exporter-1.8.2.linux-amd64.tar.gz",
      "sudo cp node_exporter-1.8.2.linux-amd64/node_exporter /usr/local/bin/",
      "rm -rf node_exporter-1.8.2.linux-amd64*",
      "printf '[Unit]\\nDescription=Node Exporter\\nAfter=network.target\\n\\n[Service]\\nUser=ec2-user\\nExecStart=/usr/local/bin/node_exporter\\nRestart=always\\n\\n[Install]\\nWantedBy=multi-user.target\\n' | sudo tee /etc/systemd/system/node_exporter.service > /dev/null",
      "sudo systemctl daemon-reload",
      "sudo systemctl enable node_exporter",

      "mkdir -p ~/.ssh && echo '${var.ssh_public_key}' >> ~/.ssh/authorized_keys"
    ]
  }
}
