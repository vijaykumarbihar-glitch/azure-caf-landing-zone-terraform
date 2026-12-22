# Azure CAF Landing Zone — Architecture & Study Notes

## 1. Microsoft CAF 6 Pillars
- **Plan**: Workload inventory, migration rationalization, TCO & wave planning
- **Ready**: Tenant Root MG, Platform/Landing Zone MGs, Hub-and-Spoke CIDR, Terraform foundation
- **Adopt**: Repeatable Dev → UAT → Prod migrations, cutover & hypercare
- **Govern**: Azure Policy, initiatives, mandatory tags, exemption expiry, onboarding/offboarding
- **Secure**: Entra ID RBAC/PIM/MFA, Firewall, UDRs, Private Endpoints, Defender for Cloud
- **Manage**: Azure Monitor, Log Analytics, Backup/DR (RTO/RPO), drift detection

## 2. Management Group Design Notes
- Assign **policies and RBAC at Management Group scope** — never one-by-one on resources.
- Separate **Platform** (Identity, Management, Connectivity) from **Application Landing Zones** (`Dev`, `UAT`, `Prod`).
- Keep **Sandbox** isolated with spend caps and zero production peering.
- Move retired subscriptions to **Decommissioned MG** before final deletion.

## 3. IPAM & Hub-and-Spoke Checklist
- Audit **on-premises CIDR** before choosing Azure VNet ranges (zero overlap!).
- Reserve dedicated Hub subnets: `AzureFirewallSubnet` (`/26`+), `GatewaySubnet` (`/27`+), `AzureBastionSubnet` (`/26`+).
- Enable `allow_forwarded_traffic = true` on peering when routing via Hub Firewall/NVA.
- Centralize **Private DNS Zones** in Connectivity/Hub subscription.

## 4. Terraform State Security
- Use **Azure AD auth** (`use_azuread_auth = true`), state locking, blob versioning, TLS 1.2+, and Private Endpoint access.
- Humans get read-only access; pipelines run with least-privilege Service Principal / Managed Identity.

## 5. Quick Interview Q&A
- **Why Management Groups?** Inherited governance, policy compliance, and RBAC across multiple subscriptions at scale.
- **Policy Exemption best practice?** Written justification + compensating control + time-bound expiration date + security approval.
- **Hub-and-Spoke benefit?** Centralized egress inspection, shared ExpressRoute/VPN Gateway, cost savings, and clean blast-radius isolation.