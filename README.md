# Azure CAF Landing Zone (Terraform)

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Azure](https://img.shields.io/badge/Microsoft_Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)
![DevSecOps](https://img.shields.io/badge/DevSecOps-TFLint_%7C_tfsec_%7C_TruffleHog-238636?style=for-the-badge)

Modular **Microsoft Cloud Adoption Framework (CAF)** Enterprise Azure Landing Zone built with **Terraform**, designed for multi-subscription governance across **Dev, UAT, and Production**.

## Architecture

```mermaid
flowchart TD
    ROOT["Tenant Root Group"] --> PLAT["Platform MG (Identity, Management, Connectivity)"]
    ROOT --> LZ["Landing Zones MG (Dev / UAT / Prod)"]
    ROOT --> SBX["Sandbox MG"]
    ROOT --> DEC["Decommissioned MG"]
    PLAT --> HUB["Hub VNet (10.16.0.0/22) - Firewall, Bastion, Private DNS"]
    ONPREM["On-Premises DC"] <-->|"ExpressRoute / VPN Gateway"| HUB
    HUB <-->|"Peering + UDR"| DEV["Spoke VNet: Dev (10.40.0.0/22)"]
    HUB <-->|"Peering + UDR"| UAT["Spoke VNet: UAT (10.30.0.0/22)"]
    HUB <-->|"Peering + UDR"| PROD["Spoke VNet: Prod (10.20.0.0/22)"]
```

## Structure

```text
.
├── environments/hub/
│   ├── backend.tf               # Encrypted Azure AD RBAC remote state
│   ├── main.tf                  # Root module composition
│   └── variables.tf
├── modules/
│   ├── management-groups/       # Platform, Landing Zones, Sandbox, Decommissioned MGs
│   ├── hub-spoke-network/       # Hub VNet, Firewall/Gateway/Bastion subnets, Spoke peering & Private DNS
│   └── governance-policy/       # Azure Policy assignments at MG scope
└── .github/workflows/
    └── terraform-devsecops.yml  # fmt, validate, TFLint, tfsec & TruffleHog
```

## Security & Governance Controls
- Remote state backend with Entra ID RBAC, TLS 1.2+, locking, and encryption at rest
- Allowed-region & governance policy assignment at Management Group scope
- Shift-left CI: `terraform fmt`, `TFLint`, `tfsec`, and `TruffleHog`

> Maintained by **Vijay Kumar** — DevSecOps Engineer & Azure Cloud Architect | [LinkedIn](https://www.linkedin.com/in/vijay-kumar-hwl)