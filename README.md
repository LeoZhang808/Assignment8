# Assignment 9 — Monitoring with Prometheus & Grafana

Custom AWS AMI built with Packer (Amazon Linux 2023 + Docker + node\_exporter), deployed via Terraform into a VPC with a bastion host, 6 private EC2 instances, and a dedicated monitoring instance running Prometheus and Grafana.


## Prerequisites

- AWS CLI configured (`aws configure`)
- [Packer](https://developer.hashicorp.com/packer/install) installed
- [Terraform](https://developer.hashicorp.com/terraform/install) installed
- An AWS EC2 key pair created in your region
- Your SSH public key (e.g. `~/.ssh/id_rsa.pub`)

## 1. Build the AMI with Packer

Edit `packer/variables.pkrvars.hcl` and set your SSH public key:

```
ssh_public_key = "ssh-ed25519 AAAA... your-key-here"
```

Then build the AMI:

```bash
cd packer
packer init .
packer build -var-file="variables.pkrvars.hcl" ami.pkr.hcl
```

Note the AMI ID from the output (e.g. `ami-0abc123...`).

The AMI includes **Docker** and **Prometheus node\_exporter** (enabled as a systemd service so it starts on every boot).

## 2. Deploy Infrastructure with Terraform

```bash
cd terraform
terraform init
terraform apply \
  -var "ami_id=ami-0abc123..." \
  -var "my_ip=$(curl -s ifconfig.me)/32" \
  -var "key_name=your-key-pair-name"
```

## 3. Connect to Private Instances via Bastion

```bash
ssh-add ~/.ssh/your_private_key
ssh -A ec2-user@<bastion-public-ip>

# From the bastion:
ssh ec2-user@<private-instance-ip>
```

## 4. Access Prometheus

Since Prometheus runs in the private subnet, use an SSH tunnel through the bastion:

```bash
ssh -L 9090:<monitoring-private-ip>:9090 ec2-user@<bastion-public-ip>
```

Then open **http://localhost:9090** in your browser.

## 5. Access Grafana

Open a tunnel (can combine with the Prometheus tunnel):

```bash
ssh -L 3000:<monitoring-private-ip>:3000 -L 9090:<monitoring-private-ip>:9090 ec2-user@<bastion-public-ip>
```

Then open **http://localhost:3000** in your browser.

- **Username:** `admin`
- **Password:** `admin`

## Screenshots

Building the AMI with Packer

<img width="710" height="735" alt="Screenshot 2026-03-30 at 3 29 23 PM" src="https://github.com/user-attachments/assets/3af8a2d9-8e2a-420c-82a0-7b801e24977d" />

Building the 8 EC2 instances with Terraform

<img width="833" height="678" alt="Screenshot 2026-04-01 at 4 09 03 PM" src="https://github.com/user-attachments/assets/968528fa-b370-4501-b4cf-a7aa63968ae4" />

Accessing the dashboard through localhost

Memory: 

<img width="861" height="590" alt="Screenshot 2026-04-01 at 4 10 10 PM" src="https://github.com/user-attachments/assets/16812eb3-8f85-4688-8ac4-623fa466b296" />

CPU:

<img width="869" height="556" alt="Screenshot 2026-04-01 at 4 10 04 PM" src="https://github.com/user-attachments/assets/1bba09ee-afd5-4b2d-8230-560467157d36" />



