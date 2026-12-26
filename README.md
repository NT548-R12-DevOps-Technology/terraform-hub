# Terraform Hub – Cloud-Native Infrastructure for Kubernetes

This repository contains the **Infrastructure as Code (IaC)** implementation for provisioning **cloud-native Kubernetes infrastructure on AWS** using **Terraform**.

The Terraform Hub is responsible for defining and managing all **infrastructure-layer resources**, while system configuration, Kubernetes bootstrapping, and observability deployment are handled separately by **Ansible**.

---

## 1. Overview

The objective of this project is to design and provision a **cloud-native infrastructure foundation** capable of supporting Kubernetes clusters in environments that closely resemble real-world production deployments.

---

## 2. Infrastructure Overview

The infrastructure is provisioned using Terraform with a **module-based architecture**.

Each Terraform module is responsible for a specific layer of the infrastructure, including:

- Networking and routing
- Security and IAM
- Compute resources for Kubernetes platforms
- Supporting cloud-native components

Terraform outputs are intentionally structured to be consumed by external automation tools, enabling seamless integration with configuration management and operational workflows.

---

## 2.1 k0s Platform (`environments/k0s/`)

The **k0s platform** is split into a shared services VPC (`k0s/shared`) and 3 independent Kubernetes clusters (`dev`, `stag`, `prod`) connected via VPC Peering:

| Environment | VPC CIDR | Prefix | Nodes & Specs | Ansible Inventory |
| --- | --- | --- | --- | --- |
| `k0s/shared` | `10.19.0.0/16` | `k0s-shared` | OpenVPN (`t3.micro`), Observability (`monitoring` `t3.medium` `.21.10`: Grafana + Prometheus + Loki) (`Harbor + MinIO` temporarily commented out) | `ansible-hub/inventories/k0s/shared/` |
| `k0s/dev` | `10.10.0.0/16` | `k0s-dev` | 1 Master (`t3.small`, 8 GiB) + 1 Worker (`t3.medium`, 30 GiB EBS) + ALB + Peering | `ansible-hub/inventories/k0s/dev/` |
| `k0s/stag` | `10.11.0.0/16` | `k0s-stag` | 1 Master (`t3.small`, 8 GiB) + 3 Workers (`t3.medium`, 30 GiB EBS across 3 AZs) + ALB + Peering | `ansible-hub/inventories/k0s/stag/` |
| `k0s/prod` | `10.12.0.0/16` | `k0s-prod` | 1 Master (`t3.small`, 8 GiB) + 3 Workers (`t3.medium`, 30 GiB EBS across 3 AZs) + ALB + Peering | `ansible-hub/inventories/k0s/prod/` |

![Staging Environment Architecture](images/staging-env.png)

### List k0s EC2 instances

Use AWS CLI to show all non-terminated EC2 instances in the Singapore region as a table:

```bash
aws ec2 describe-instances \
  --region ap-southeast-1 \
  --filters 'Name=instance-state-name,Values=pending,running,stopping,stopped' \
  --query 'Reservations[].Instances[].{Name:Tags[?Key==`Name`]|[0].Value,ID:InstanceId,State:State.Name,Type:InstanceType,PrivateIP:PrivateIpAddress,PublicIP:PublicIpAddress,AZ:Placement.AvailabilityZone}' \
  --output table
```

### Provision `k0s/shared` (Apply First)

`k0s/shared` creates `k0s-shared-vpc`, OpenVPN bastion, and the Observability node (`10.19.21.10`). Deploy it **before** `dev`, `stag`, or `prod` so VPC peering can look up `k0s-shared-vpc`:

```powershell
cd environments/k0s/shared
terraform init
terraform validate
terraform plan
terraform apply
```

### Provision Independent `k0s` Clusters (`dev`, `stag`, `prod`)

Each cluster can be created or destroyed independently to save cost:

```powershell
# Dev cluster (1 master t3.small + 1 worker t3.medium, 30 GiB EBS)
cd environments/k0s/dev
terraform init
terraform plan
terraform apply

# Staging cluster (1 master t3.small + 3 workers t3.medium, 30 GiB EBS)
cd environments/k0s/stag
terraform init
terraform plan
terraform apply

# Production cluster (1 master t3.small + 3 workers t3.medium, 30 GiB EBS across 3 AZs)
cd environments/k0s/prod
terraform init
terraform plan
terraform apply
```

To tear down an individual cluster without affecting `k0s/shared` or other clusters:

```powershell
terraform -chdir=environments/k0s/dev destroy
terraform -chdir=environments/k0s/stag destroy
terraform -chdir=environments/k0s/prod destroy
# Destroy shared last after all peered clusters are destroyed:
terraform -chdir=environments/k0s/shared destroy
```

---

## 2.2 EKS Platform (`environments/eks/`)

The **production environment** represents a highly available, secure, and cloud-native Kubernetes platform deployed on **Amazon Elastic Kubernetes Service (EKS)**.

This environment is designed to closely reflect real-world enterprise Kubernetes deployments on AWS, with an emphasis on scalability, resilience, and operational best practices.

![Production Environment Architecture](images/prod-env.png)

### Production Environment Overview

The production architecture is deployed within a dedicated **AWS VPC** and spans **multiple Availability Zones (AZs)** to ensure high availability and fault tolerance.

At a high level, the production environment consists of:

- An Amazon EKS cluster deployed across multiple private subnets
- Worker nodes distributed evenly across Availability Zones
- Kubernetes workloads running as containerized applications
- A centralized observability infrastructure
- Secure management access through a controlled VPN entry point
- Public access to applications via an Application Load Balancer (ALB)
- Controlled outbound internet access via a NAT Gateway

This design follows AWS and Kubernetes best practices by isolating application workloads in private subnets while exposing only well-defined entry points to the public internet.

---

### Production Architecture Characteristics

#### Multi-AZ and High Availability Design

- The VPC is segmented across multiple Availability Zones
- Each Availability Zone contains one or more private subnets
- EKS worker nodes are distributed across all AZs
- Kubernetes scheduling mechanisms provide resilience against
  node-level and AZ-level failures

---

#### Amazon EKS Platform

- The Kubernetes control plane is fully managed by Amazon EKS
- Worker nodes operate exclusively in private subnets
- Node groups are designed for scalability and fault tolerance
- Kubernetes-native mechanisms handle pod scheduling and recovery

---

#### Application Traffic Flow

- External client traffic is routed through an
  **Application Load Balancer (ALB)**
- The ALB forwards traffic to Kubernetes services within the cluster
- Only explicitly defined services are exposed publicly
- Internal cluster communication remains private and isolated

---

#### Observability Infrastructure

- Observability components are provisioned as dedicated infrastructure
- Core capabilities include:
  - Metrics collection
  - Log aggregation
  - Distributed tracing
- This separation improves system stability and reduces the blast
  radius of monitoring components during failure scenarios

---

#### Secure Network Access

- Management access is provided through a controlled VPN entry point
- No direct administrative access is exposed to the public internet
- Infrastructure access follows the principle of least privilege

---

## 3. Setup and Provisioning

### 3.1 Generate SSH Keypair (1st time)

Run from `project/terraform-hub/`:

**PowerShell (Windows):**
```powershell
New-Item -ItemType Directory -Force -Path ..\key_pair | Out-Null; ssh-keygen -t rsa -b 4096 -f ..\key_pair\k0s_key -N '""' -C "k0s-key"
```

**Bash / WSL (Linux):**
```bash
mkdir -p ../key_pair && ssh-keygen -t rsa -b 4096 -f ../key_pair/k0s_key -N "" -C "k0s-key" && chmod 600 ../key_pair/k0s_key
```

### 3.2 Provision `eks`

```powershell
cd environments/eks
terraform init
terraform plan
terraform apply
```

After `apply` completes, Terraform writes the Ansible inventories under `ansible-hub/inventories/k0s/<env>/` (for `k0s`) or `ansible/inventories/production/` (for `eks`).

---
## 4. Repository Scope and Responsibilities

This repository is responsible for:

- Provisioning AWS infrastructure resources
- Defining network and security boundaries
- Preparing Kubernetes-ready compute environments
- Exposing infrastructure metadata via Terraform outputs

This repository explicitly **does not** handle:

- Operating system configuration
- Kubernetes installation or bootstrapping
- Application deployment
- Observability configuration
- Day-2 operational workflows

These responsibilities are handled by the **Ansible Hub**.

---

## Author

This project is developed as part of a **cloud-native infrastructure and DevOps study**, with an emphasis on infrastructure design, Kubernetes platforms, and production-ready architecture patterns.
