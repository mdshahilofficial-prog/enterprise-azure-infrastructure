# IP Address Allocation Plan

## 1. Purpose

This document records the private IPv4 address allocation for the Azure hub-and-spoke network. It is intended to prevent overlapping ranges and support future subnet expansion.

## 2. Address planning principles

- Use RFC 1918 private address space.
- Assign a unique address block to each VNet.
- Avoid overlap with on-premises, VPN, ExpressRoute, peered, and other connected networks.
- Allocate larger VNet blocks to allow future subnet growth.
- Use consistent subnet patterns across environments.
- Reserve address space for future services without deploying unused subnets automatically.
- Remember that Azure reserves five IP addresses in each subnet.

## 3. Enterprise address reservation

The project reserves the following portion of private address space:

| Reservation | CIDR | Notes |
|---|---|---|
| Project address pool | `10.0.0.0/8` | Logical planning pool for this isolated portfolio design |
| Hub | `10.0.0.0/16` | Shared networking |
| Dev | `10.1.0.0/16` | Development |
| Staging | `10.2.0.0/16` | Staging |
| Production | `10.3.0.0/16` | Production |
| Future expansion | `10.4.0.0/16`–`10.255.0.0/16` | Reserved, not currently allocated |

The `10.0.0.0/8` block is a planning envelope, not a single VNet to create.

## 4. Hub VNet

**VNet:** `vnet-eai-hub-cin-001`  
**Address space:** `10.0.0.0/16`

| Subnet | CIDR | Usable address count (Azure reserves 5) | Purpose |
|---|---:|---:|---|
| `AzureFirewallSubnet` | `10.0.0.0/26` | 59 | Azure Firewall |
| `AzureBastionSubnet` | `10.0.0.64/26` | 59 | Azure Bastion |
| `snet-shared-services` | `10.0.1.0/24` | 251 | Shared services |
| `GatewaySubnet` | `10.0.2.0/27` | 27 | Future VPN/ExpressRoute gateway |

The above subnet sizes are initial design values. Validate the selected service SKU's current subnet requirements before provisioning. Do not deploy a gateway subnet unless a gateway is part of the implementation.

## 5. Dev spoke

**VNet:** `vnet-eai-dev-cin-001`  
**Address space:** `10.1.0.0/16`

| Subnet | CIDR | Purpose |
|---|---|---|
| `snet-dev-workload` | `10.1.1.0/24` | General workload resources |
| `snet-dev-private-endpoints` | `10.1.2.0/24` | Private endpoints |
| `snet-dev-management` | `10.1.3.0/24` | Controlled management resources |

## 6. Staging spoke

**VNet:** `vnet-eai-stg-cin-001`  
**Address space:** `10.2.0.0/16`

| Subnet | CIDR | Purpose |
|---|---|---|
| `snet-stg-workload` | `10.2.1.0/24` | General workload resources |
| `snet-stg-private-endpoints` | `10.2.2.0/24` | Private endpoints |
| `snet-stg-management` | `10.2.3.0/24` | Controlled management resources |

## 7. Production spoke

**VNet:** `vnet-eai-prod-cin-001`  
**Address space:** `10.3.0.0/16`

| Subnet | CIDR | Purpose |
|---|---|---|
| `snet-prod-workload` | `10.3.1.0/24` | General workload resources |
| `snet-prod-private-endpoints` | `10.3.2.0/24` | Private endpoints |
| `snet-prod-management` | `10.3.3.0/24` | Controlled management resources |

## 8. Allocation summary

| Network | CIDR | Mask |
|---|---|---|
| Hub | `10.0.0.0/16` | /16 |
| Dev | `10.1.0.0/16` | /16 |
| Staging | `10.2.0.0/16` | /16 |
| Production | `10.3.0.0/16` | /16 |

All four VNet address spaces are non-overlapping.

## 9. Terraform implementation guidance

Represent address spaces and subnet definitions as environment configuration rather than hard-coding them inside reusable modules.

A future input structure may resemble:

```hcl
network_config = {
  hub = {
    address_space = ["10.0.0.0/16"]
  }

  dev = {
    address_space = ["10.1.0.0/16"]
  }

  staging = {
    address_space = ["10.2.0.0/16"]
  }

  prod = {
    address_space = ["10.3.0.0/16"]
  }
}
```

This is an illustrative data structure, not a complete Terraform configuration.

Add validation or automated tests to detect overlapping CIDR ranges before deployment.

## 10. Pre-deployment checks

- Confirm no overlap with existing Azure VNets.
- Confirm no overlap with corporate/on-premises networks.
- Confirm no overlap with VPN or ExpressRoute routes.
- Confirm selected Azure services' subnet requirements.
- Confirm subnet sizes are sufficient for service scaling.
- Confirm private endpoint DNS and routing requirements.
- Update this document whenever an address range changes.
