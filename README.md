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

```bash
ssh-add ~/.ssh/your_private_key
ssh -A ec2-user@<bastion-public-ip>
# From bastion:
ssh ec2-user@<private-instance-ip>
```

## Screenshots

Building the AMI with Packer

<img width="710" height="735" alt="Screenshot 2026-03-30 at 3 29 23 PM" src="https://github.com/user-attachments/assets/3af8a2d9-8e2a-420c-82a0-7b801e24977d" />

Building the 7 EC2 instances with Terraform

<img width="674" height="586" alt="Screenshot 2026-03-30 at 3 47 24 PM" src="https://github.com/user-attachments/assets/07e599cc-7879-4685-9260-bc1824f25b07" />

SSH into the Bastion EC2

<img width="576" height="269" alt="Screenshot 2026-03-30 at 3 48 36 PM" src="https://github.com/user-attachments/assets/16ed953b-961b-47e0-9d95-cac99dec1dfb" />

SSH into private EC2 from Bastion 

<img width="553" height="257" alt="Screenshot 2026-03-30 at 3 49 10 PM" src="https://github.com/user-attachments/assets/4a88363b-4368-4da5-b204-e33e3296c250" />

