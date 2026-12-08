# Hub-and-Spoke Network Design

## 1. Purpose

This document defines the target virtual network topology for the Enterprise Azure Infrastructure Automation project. The design separates shared network capabilities from environment-specific workloads and provides a foundation for controlled connectivity.

## 2. Design principles

- Centralize shared network capabilities in a hub VNet.
- Isolate Dev, Staging, and Production in separate spoke VNets.
- Use non-overlapping CIDR ranges.
- Apply NSGs to enforce subnet-level traffic controls.
- Use UDRs only where a defined traffic path requires them.
- Do not assume that VNet peering provides transitive routing.
- Minimize public IP addresses and public service exposure.
- Make expensive services optional during development.
- Document and test allowed and denied traffic flows.

## 3. Logical topology

```text
                         On-premises / Internet
                                  |
                         (Future connectivity)
                                  |
                         +------------------+
                         |      HUB VNet    |
                         |   10.0.0.0/16    |
                         |                  |
                         | Shared services  |
                         | Firewall*        |
                         | Bastion*         |
                         +--------+---------+
                                  |
                  +---------------+---------------+
                  |               |               |
              Peering          Peering          Peering
                  |               |               |
          +-------+------+ +------+-------+ +-----+--------+
          | DEV SPOKE    | | STAGING      | | PROD SPOKE   |
          | 10.1.0.0/16  | | 10.2.0.0/16  | | 10.3.0.0/16 |
          +--------------+ +--------------+ +--------------+
```

`*` Azure Firewall and Azure Bastion are optional deployment components in the portfolio implementation because they incur ongoing charges.

## 4. Virtual network allocation

| VNet | Address space | Purpose |
|---|---|---|
| Hub | `10.0.0.0/16` | Shared services and centralized network capabilities |
| Dev | `10.1.0.0/16` | Development workloads |
| Staging | `10.2.0.0/16` | Pre-production workloads |
| Production | `10.3.0.0/16` | Production workloads |

These ranges are proposed for this isolated portfolio lab. Before reuse in an organization, check for overlap with existing VNets, VPN, ExpressRoute, peered networks, and on-premises address spaces.

## 5. Hub subnet design

| Subnet name | CIDR | Purpose | Notes |
|---|---|---|---|
| `AzureFirewallSubnet` | `10.0.0.0/26` | Azure Firewall | Reserved name; confirm current Azure Firewall subnet sizing and SKU requirements |
| `AzureBastionSubnet` | `10.0.0.64/26` | Azure Bastion | Reserved name; /26 is the minimum baseline for supported Bastion deployments |
| `snet-shared-services` | `10.0.1.0/24` | Shared services | Only deploy services that require placement in the hub |
| `GatewaySubnet` | `10.0.2.0/27` | Future VPN/ExpressRoute gateway | Reserved for a future gateway; not deployed initially |

Azure reserves five IP addresses in each subnet. Azure service-specific subnet requirements can change; verify current service documentation before deployment.

## 6. Spoke subnet design

Each spoke reserves a consistent initial subnet layout. The precise use of each subnet will be selected based on the infrastructure services actually deployed.

### Dev spoke — `10.1.0.0/16`

| Subnet | CIDR | Intended purpose |
|---|---|---|
| `snet-dev-workload` | `10.1.1.0/24` | General workload resources |
| `snet-dev-private-endpoints` | `10.1.2.0/24` | Private endpoints, where supported |
| `snet-dev-management` | `10.1.3.0/24` | Controlled management resources |

### Staging spoke — `10.2.0.0/16`

| Subnet | CIDR | Intended purpose |
|---|---|---|
| `snet-stg-workload` | `10.2.1.0/24` | General workload resources |
| `snet-stg-private-endpoints` | `10.2.2.0/24` | Private endpoints, where supported |
| `snet-stg-management` | `10.2.3.0/24` | Controlled management resources |

### Production spoke — `10.3.0.0/16`

| Subnet | CIDR | Intended purpose |
|---|---|---|
| `snet-prod-workload` | `10.3.1.0/24` | General workload resources |
| `snet-prod-private-endpoints` | `10.3.2.0/24` | Private endpoints, where supported |
| `snet-prod-management` | `10.3.3.0/24` | Controlled management resources |

These are reserved address allocations, not a requirement to deploy resources into every subnet. Some services have subnet delegation or private endpoint network-policy requirements that must be configured appropriately.

## 7. VNet peering

Create bidirectional peering relationships between the hub and each spoke:

- Hub ↔ Dev
- Hub ↔ Staging
- Hub ↔ Production

For each peering, configure the appropriate `allow_virtual_network_access` and `allow_forwarded_traffic` settings based on the final routing design.

Do not enable gateway transit or remote gateway use unless a VPN/ExpressRoute gateway is actually deployed and the design requires it.

### Important Azure networking behavior

VNet peering is non-transitive. If Dev and Production are each peered with the hub, Dev does not automatically gain connectivity to Production through the hub.

Where traffic must be inspected centrally, the design needs:
- UDRs on the relevant spoke subnets.
- A suitable network virtual appliance or Azure Firewall in the hub.
- IP forwarding and routing configuration where required.
- Firewall network/application rules.
- Return-path routing and symmetry checks.
- Connectivity tests for both permitted and denied flows.

## 8. Traffic flow policy

The following is the intended policy direction; exact rules will be implemented only after required flows are confirmed.

| Source | Destination | Default design |
|---|---|---|
| Authorized admin | Azure resources | Through approved management path |
| Dev workload | Dev workload | Only required ports and sources |
| Staging workload | Staging workload | Only required ports and sources |
| Production workload | Production workload | Explicitly permitted flows only |
| Dev | Production | Deny by default |
| Staging | Production | Deny by default unless approved |
| Spoke | Hub shared services | Allow only required services |
| Spoke | Internet | Explicit outbound design; do not assume default outbound access |
| Internet | Private workload | Deny by default |

NSGs are stateful. Rules should be specific, documented, and tested. Avoid broad `Any` source/destination rules unless there is a justified platform requirement.

## 9. Outbound connectivity

Outbound connectivity will be selected deliberately:
- Azure Firewall can provide centralized outbound inspection and policy enforcement.
- NAT Gateway can provide subnet-level outbound connectivity with scalable SNAT.
- These services solve different requirements and should not be deployed together by default without a routing and cost rationale.
- Route tables must be designed consistently with the selected outbound pattern.
- Validate the current Azure default outbound access behavior and use explicit outbound connectivity for new designs.

The initial implementation will make the selected egress pattern configurable. It will not silently create a costly network appliance.

## 10. Administrative access

Azure Bastion is the preferred browser-based administrative access option for supported VM scenarios, avoiding direct inbound SSH/RDP exposure to workload VMs.

For the portfolio lab:
- Bastion is optional and disabled unless explicitly enabled.
- No SSH/RDP from `0.0.0.0/0`.
- Use Entra ID/RBAC and just-in-time or equivalent controls where supported and appropriate.
- Use private access paths and approved source ranges.
- Do not expose management endpoints merely to simplify a demo.

## 11. Private endpoints and DNS

Private endpoints may be used for supported PaaS services such as Storage and Key Vault.

The implementation must:
- Create the required private DNS zones.
- Link zones to the VNets that require name resolution.
- Verify DNS resolution from each intended client network.
- Configure private endpoint network policies according to current Azure requirements.
- Decide whether private DNS is centrally managed in the hub or linked to each spoke.

A private endpoint without correct DNS configuration may exist but still be unusable by clients.

## 12. Security controls

- NSGs on relevant subnets.
- Azure Firewall policy if centralized inspection is enabled.
- Route tables for deliberate traffic steering.
- No unnecessary public IPs.
- Private endpoints for supported services where appropriate.
- RBAC for network resource administration.
- Activity and diagnostic logging for supported resources.

## 13. Validation plan

After deployment, validate:
1. VNet address spaces do not overlap.
2. All expected peerings are connected.
3. Routes point to the intended next hop.
4. Required hub-to-spoke and spoke-to-hub flows work.
5. Unapproved cross-environment flows fail.
6. DNS resolves private endpoint names to private addresses where intended.
7. No workload management port is unintentionally exposed to the internet.
8. Optional services are deployed only when enabled.

## 14. Cost considerations

Azure Firewall, Bastion, NAT Gateway, public IP addresses, and data processing can incur charges. Keep them disabled in development until the relevant phase is being tested. Review the current Azure Pricing Calculator and regional SKU availability before enabling them.
