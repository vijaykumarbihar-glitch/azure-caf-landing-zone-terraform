# Azure CAF Landing Zone — Basic to Advanced Complete Notes

> Master guide for understanding, designing, automating, governing, and troubleshooting **Enterprise Azure Landing Zones** using the **Microsoft Cloud Adoption Framework (CAF)** and **Terraform**.

---

## 🟢 Level 1: BASIC (Foundations & Mental Model)

### 1.1 Azure Resource Hierarchy (Top → Bottom)
```text
Microsoft Entra ID Tenant (Identity Boundary)
  └── Root Management Group
        └── Management Groups (Policy & RBAC Governance)
              └── Subscriptions (Billing, Quota & Blast-Radius Boundary)
                    └── Resource Groups (Lifecycle Container)
                          └── Resources (VNet, VM, Key Vault, Storage, SQL...)
```
- **Why do Management Groups exist?** Applying RBAC or Azure Policy individually on 50 subscriptions does not scale. Putting subscriptions inside a Management Group lets rules **inherit automatically** downwards.
- **Why separate subscriptions (`Dev`, `UAT`, `Prod`)?** Isolates billing, API rate limits/quotas, RBAC blast radius, and change-control policies.

### 1.2 What is a Landing Zone?
Think of a **Landing Zone** like a ready-to-move-in smart apartment building: electricity (networking), security guards (Firewall/RBAC/Policy), water (DNS/shared services), and CCTV (Azure Monitor) are already built — application teams just move their workloads in.

### 1.3 The 6 CAF Pillars
| Pillar | Simple Question It Answers |
| :--- | :--- |
| **Plan** | *What are we moving, why, and in what order?* |
| **Ready** | *Is our Azure foundation (MG, Network, Identity, IaC) ready?* |
| **Adopt** | *How do we migrate or build workloads safely in waves?* |
| **Govern** | *How do we enforce rules, tags, compliance, and cost guardrails?* |
| **Secure** | *How do we protect Identity, Network, Governance, and Compute?* |
| **Manage** | *How do we monitor, back up, recover, and detect drift on Day 2?* |

---

## 🟡 Level 2: INTERMEDIATE (Core Architecture & Design)

### 2.1 Enterprise Management Group Hierarchy
```text
Tenant Root Group
├── Platform MG
│   ├── Identity Subscription       (AD DS / Domain Controllers / Entra Connect)
│   ├── Management Subscription     (Log Analytics, Automation, Monitor, Recovery Vault policies)
│   └── Connectivity Subscription   (Hub VNet, Azure Firewall, ExpressRoute/VPN, Private DNS)
├── Landing Zones MG
│   ├── Prod MG                     (Strict change, DR & Defender policies)
│   ├── UAT MG                      (Pre-prod parity, moderate controls)
│   └── Dev MG                      (Auto-shutdown, strict budget alerts)
├── Sandbox MG                      (Isolated experiments, zero Prod peering, budget cap)
└── Decommissioned MG               (Quarantine before final subscription cancellation)
```

### 2.2 Entra ID, RBAC & Privileged Access
- **Group-Based RBAC Only**: Never assign permissions directly to individual users. Use security groups (`grp-platform-netops`, `grp-app-prod-readers`, `grp-tf-pipeline-spn`).
- **Least Privilege**: Grant the narrowest role (`Reader`, `Network Contributor`, custom role) at the lowest needed scope.
- **MFA & PIM**: Enforce MFA for all users and **Privileged Identity Management (PIM)** for just-in-time elevation (zero permanent `Owner` / `Global Admin` standing access).

### 2.3 Hub-and-Spoke Networking & IPAM
- **CIDR Planning Rule**: Always audit **on-premises DC, branch, and VPN routes FIRST** so Azure VNets have **zero IP overlap**.
- **Required Hub Subnet Names (exact names matter in Azure!)**:
  - `AzureFirewallSubnet` — minimum `/26` (recommend `/25` or `/24` for scaling)
  - `GatewaySubnet` — minimum `/27` (recommend `/26` for ExpressRoute + VPN coexistence)
  - `AzureBastionSubnet` — minimum `/26`
- **Peering Flags for Transitive Firewall Routing**:
  - `allow_virtual_network_access = true`
  - `allow_forwarded_traffic = true` (critical so Firewall can inspect forwarded spoke packets)
  - `allow_gateway_transit = true` (Hub) / `use_remote_gateways = true` (Spoke — only when a gateway actually exists in Hub!)
- **UDR (User Defined Route)**: Associate a Route Table on every spoke workload subnet sending `0.0.0.0/0` (and cross-spoke traffic) to **Next Hop: Virtual Appliance → Azure Firewall Private IP**.

### 2.4 Azure Policy & Initiatives
- **Policy Definition**: One single rule (e.g., *Allowed locations*, *Deny public IP*).
- **Policy Initiative (Set)**: Bundle of related policies assigned together (e.g., *CIS Azure Benchmark*, *Zero-Public-Exposure Baseline*).
- **Policy Effects**:
  - `Audit` (log only — safe first step for brownfield!)
  - `Deny` (block non-compliant deployment)
  - `DeployIfNotExists` (auto-remediate, e.g., enable Diagnostic Settings)
  - `Modify` (auto-add/inherit resource tags)

---

## 🔴 Level 3: ADVANCED (Production Operations, Edge Cases & Interviews)

### 3.1 Automated Subscription Vending Lifecycle
**Onboarding Checklist (via Terraform):**
1. Provision subscription alias inside target MG (`Prod` / `UAT` / `Dev`).
2. Assign Entra ID RBAC groups & Defender for Cloud plan.
3. Deploy Spoke VNet with pre-allocated IPAM CIDR, NSGs, and UDRs.
4. Peer Spoke ↔ Hub & link central **Private DNS Zones**.
5. Enable Diagnostic Settings streaming to central Log Analytics.
6. Attach Azure Consumption Budget alerts (50% / 80% / 100%).

**Offboarding Checklist:**
1. Verify zero active app dependencies & traffic logs.
2. Take final backup snapshot (if compliance requires retention).
3. Remove VNet peering, DNS links, and RBAC assignments.
4. Move subscription to **Decommissioned MG** (quarantine period, e.g., 30 days).
5. Cancel subscription and update IPAM sheet to reclaim CIDR.

### 3.2 Policy Exemption Governance (Audit-Ready)
Never delete a policy to unblock one team. Always create a **Policy Exemption** with:
1. Business & technical justification
2. Compensating control (e.g., extra NSG rule / private-only access)
3. **Mandatory expiry date** (30–90 days max)
4. Approval record from Security & Architecture Lead

### 3.3 Terraform Remote State Security Architecture
- Store `.tfstate` inside a **dedicated Management/Platform storage account**.
- Enable `use_azuread_auth = true`, disable Shared Key access where possible.
- Enable **Private Endpoint** + disable public network access on the state storage account.
- Enable **Blob Versioning & Soft Delete (30 days)** to recover from accidental state corruption.
- Split state files by **blast radius** (e.g., `mgmt-groups.tfstate`, `hub-network.tfstate`, `spoke-app1.tfstate`) — never one giant monolithic state file!

### 3.4 Common Production Pitfalls & Fixes
| Problem | Root Cause | Fix |
| :--- | :--- | :--- |
| Asymmetric routing breaks TCP | Spoke A → Firewall → Spoke B, return goes direct | Add UDRs on **both** spokes pointing cross-spoke CIDR to Firewall |
| Private Endpoint returns public IP | Missing Private DNS VNet link or DNS forwarding | Link `privatelink.*` zone to Hub + Spoke or use Azure DNS Private Resolver |
| `use_remote_gateways` fails | Hub VNet doesn't have an active VPN/ER Gateway yet | Set to `false` until Gateway deployment completes |
| Terraform state lock stuck | Interrupted CI run | Verify no run is active, then `terraform force-unlock <LOCK_ID>` |

### 3.5 Senior Interview Questions & Model Answers
1. **Q: Why can't you connect two spokes directly through Hub peering by default?**  
   *A:* VNet peering is **non-transitive**. You need a Firewall/NVA (with IP forwarding + `allow_forwarded_traffic`) or Azure Virtual WAN, plus UDRs on spoke subnets.
2. **Q: Difference between `Audit` and `Deny` in Azure Policy during a 100-app migration?**  
   *A:* Start with `Audit` on brownfield workloads to measure compliance without breaking migration waves; enforce `Deny` / `DeployIfNotExists` on net-new landing zone deployments and once remediation hits target.
3. **Q: How do you protect Azure Landing Zone changes from manual Portal edits?**  
   *A:* Combine least-privilege RBAC (no standing Owner), Azure Policy `Deny` rules, and scheduled **Terraform drift detection** (`terraform plan -detailed-exitcode`).