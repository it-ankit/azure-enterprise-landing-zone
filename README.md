# Azure Enterprise Landing Zone (Modular Terraform IaC)

[![Terraform](https://img.shields.io/badge/Terraform-1.9%2B-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Microsoft_Azure-CAF_Aligned-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-00D2FF?style=for-the-badge)](LICENSE)
[![Security](https://img.shields.io/badge/Zero_Trust-NSG_Microsegmentation-10B981?style=for-the-badge)](#security--networking-design)

Production-grade, modular **Microsoft Azure Enterprise Landing Zone** written in **Terraform**, implementing Cloud Adoption Framework (CAF) naming conventions, segmented CIDR networking (`10.0.0.0/16` / `10.10.0.0/16` / `10.20.0.0/16`), Zero-Trust NSG micro-segmentation, RBAC-enabled Key Vault secrets governance, and centralized Log Analytics observability across `dev`, `uat`, and `prod` environments.

---

## Architecture Diagram

```mermaid
flowchart TB
    Internet["Internet / External Users"] -->|"HTTPS 443 / HTTP 80"| PIP["Standard Static Public IP"]
    PIP --> WebNSG["NSG: nsg-web-subnet (Allow 80/443 Inbound)"]
    WebNSG --> WebSubnet["Web Tier Subnet (10.x.1.0/24) - NGINX + App"]
    WebSubnet -->|"TCP 5000 / Internal API"| AppNSG["NSG: nsg-app-subnet"]
    AppNSG --> AppSubnet["App Tier Subnet (10.x.2.0/24) - App Workers"]
    AppSubnet -->|"PostgreSQL TCP 5432 (scram-sha-256)"| DbNSG["NSG: nsg-db-subnet (Zero Public IP)"]
    DbNSG --> DbSubnet["DB Tier Subnet (10.x.3.0/24) - PostgreSQL 16"]

    WebSubnet -->|"Managed Identity / RBAC"| KV["Azure Key Vault (Soft-Delete + Purge Protection)"]
    AppSubnet -->|"Managed Identity / RBAC"| KV
    WebSubnet -->|"Diagnostics & Syslog"| LAW["Log Analytics Workspace"]
    DbSubnet -->|"Audit & Metrics"| LAW
```

---

## Repository Structure

```text
azure-enterprise-landing-zone/
├── modules/
│   ├── networking/          # Resource Group, VNet, Multi-Tier Subnets
│   ├── nsg/                 # Dynamic NSG Rules & Subnet Associations
│   ├── compute/             # Hardened Ubuntu 24.04 LTS VMs (SSH-only)
│   ├── keyvault/            # RBAC Key Vault with Purge Protection
│   └── monitoring/          # Log Analytics Workspace & Retention
├── environments/
│   ├── dev/                 # 10.10.0.0/16 Non-Prod Dev Workload
│   ├── uat/                 # 10.20.0.0/16 Pre-Prod Validation
│   └── prod/                # 10.0.0.0/16 Production Workload
├── .gitignore               # Blocks .tfstate, .terraform/, and real .tfvars
├── LICENSE
└── README.md
```

---

## Module Catalog

| Module | Purpose | Key Azure Resources |
| :--- | :--- | :--- |
| `modules/networking` | CAF-compliant network foundation & CIDR segmentation | `azurerm_resource_group`, `azurerm_virtual_network`, `azurerm_subnet` |
| `modules/nsg` | Zero-Trust micro-segmentation with dynamic rule maps | `azurerm_network_security_group`, `azurerm_subnet_network_security_group_association` |
| `modules/compute` | Hardened Linux compute nodes with SSH key auth only | `azurerm_linux_virtual_machine`, `azurerm_network_interface`, `azurerm_public_ip` |
| `modules/keyvault` | Centralized secrets store using Azure RBAC | `azurerm_key_vault` |
| `modules/monitoring` | Unified telemetry and retention governance | `azurerm_log_analytics_workspace` |

---

## Security & Networking Design

- **No Plaintext Passwords:** All compute VMs enforce `disable_password_authentication = true` with SSH key authentication.
- **Database Tier Isolation:** Database subnets never receive public IPs; inbound access is restricted strictly to `TCP 5432` from authorized internal subnet CIDRs.
- **Remote State Hygiene:** State files (`*.tfstate`), provider caches (`.terraform/`), and live `*.tfvars` files are excluded via `.gitignore`; `backend.tf.example` and `terraform.tfvars.example` templates are provided per environment.

---

## Quick Start

```bash
# 1. Authenticate to Azure
az login
az account set --subscription "<SUBSCRIPTION_ID>"

# 2. Navigate to target environment
cd environments/dev

# 3. Copy example config files (never commit real .tfvars)
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf

# 4. Initialize, format, validate, and plan
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
```

---

## Author

**Ankit Kumar** — Senior DevSecOps Engineer & Cloud Solutions Architect  
GitHub: [@it-ankit](https://github.com/it-ankit) | LinkedIn: [in/it-ankit](https://www.linkedin.com/in/it-ankit) | Email: `it.ankit05@gmail.com`
