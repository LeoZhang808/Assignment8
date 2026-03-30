# Assignment 8

Custom AWS AMI built with Packer (Amazon Linux + Docker), deployed via Terraform into a VPC with a bastion host and 6 private EC2 instances.


## Prerequisites

- AWS CLI configured (`aws configure`)
- [Packer](https://developer.hashicorp.com/packer/install) installed
- [Terraform](https://developer.hashicorp.com/terraform/install) installed
- An AWS key pair created in your region
- Your SSH public key (e.g. `~/.ssh/id_rsa.pub`)

## 1. Build the AMI with Packer

First, edit `packer/variables.pkrvars.hcl` and replace the SSH public key with your own:

```
ssh_public_key = "ssh-ed25519 AAAA... your-key-here"
```

You can get your public key by running `cat ~/.ssh/id_rsa.pub` (or whichever key you use).

Then build:

```bash
cd packer
packer init .
packer build -var-file="variables.pkrvars.hcl" ami.pkr.hcl
```

Note the AMI ID from the output.


## 2. Deploy Infrastructure with Terraform

```bash
cd terraform
terraform init
terraform apply \
  -var "ami_id=ami-0abc123..." \
  -var "my_ip=$(curl -s ifconfig.me)/32" \
  -var "key_name=your-key-pair-name"
```

### What to Expect

Terraform will create:
- 1 VPC with public and private subnets
- 1 Internet Gateway + 1 NAT Gateway
- 1 Bastion host in the public subnet
- 6 EC2 instances in the private subnet
- Security groups restricting SSH access

Outputs will show the bastion public IP and all private instance IPs.

## 3. Connect to Private Instances via Bastion

**Option A — SSH Agent Forwarding:**

```bash
ssh-add ~/.ssh/your_private_key
ssh -A ec2-user@<bastion-public-ip>
# From bastion:
ssh ec2-user@<private-instance-ip>
```

## Screenshots
