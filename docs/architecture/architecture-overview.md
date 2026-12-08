# Architecture Overview

## 1. Purpose

This document describes the target Azure infrastructure architecture for the Enterprise Azure Infrastructure Automation project. It establishes the major infrastructure building blocks, their responsibilities, trust boundaries, and deployment principles before Terraform implementation begins.

The project provisions an infrastructure foundation. It does not deploy a business application.

## 2. Architecture goals

- Provide repeatable infrastructure provisioning through Terraform.
- Separate development, staging, and production workloads.
- Centralize shared network and security capabilities in a hub.
- Isolate workload environments in separate spoke virtual networks.
- Restrict network paths using NSGs, route tables, and controlled inspection points.
- Protect administrative access and secrets.
- Provide a foundation for monitoring, governance, and recovery.
- Support automated, reviewed infrastructure changes.

## 3. Scope

### In scope

- Resource groups and foundational Azure resources.
- Hub and spoke VNets, subnets, peerings, NSGs, and route tables.
- Optional centralized Azure Firewall and Azure Bastion.
- Optional NAT Gateway for explicit outbound connectivity design.
- Terraform remote state and environment isolation.
- Managed identities, RBAC, Key Vault foundations, and private access patterns.
- Log Analytics and Azure Monitor foundations.
- Azure Policy and resource tagging foundations.
- CI/CD validation, scanning, plan review, approval, and apply workflows.

### Out of scope

- Application source code and application deployment.
- Kubernetes/AKS platform implementation in the initial scope.
- End-user identity lifecycle management.
- A fully operational multi-region disaster recovery deployment.
- Claims of regulatory compliance without a defined control framework and evidence.

## 4. High-level logical architecture

```text
                         Microsoft Entra ID
                                |
                    Terraform / CI-CD identity
                                |
                         Azure Subscription
                                |
              +-----------------+-----------------+
              |                                   |
       Management / State                    Workload platform
       (bootstrap layer)                           |
              |                         +---------+---------+
       State resource group             |                   |
       Storage account                 HUB VNet          Spoke VNets
       Blob container               10.0.0.0/16               |
                                    |        |          +-----+-----+
                                  Shared   Optional     |     |     |
                                  services Firewall   DEV  STAGE  PROD
                                           Bastion     VNet  VNet   VNet
                                                      |     |      |
                                                  Workload subnets in
                                                  each environment
```

This is a logical view, not a deployment diagram. Exact resource placement and route behavior will be defined in the network design and Terraform implementation.

## 5. Environment model

| Environment | Purpose | Isolation |
|---|---|---|
| Dev | Development and experimentation | Dedicated root configuration, VNet, and state key |
| Staging | Pre-production validation | Dedicated root configuration, VNet, and state key |
| Production | Production-oriented workload foundation | Dedicated root configuration, VNet, and state key; stricter approvals and access |

The initial portfolio implementation uses one Azure subscription. Separate state keys do not create a security boundary by themselves: access to the storage account, state container, and deployment identity must also be controlled. A future enterprise deployment may use separate subscriptions and management groups.

## 6. Network architecture

- A central hub VNet provides shared network capabilities.
- Dev, Staging, and Production each have a dedicated spoke VNet.
- Each spoke is peered with the hub.
- Spoke-to-spoke communication is not assumed to work through the hub; Azure VNet peering is non-transitive.
- If centralized inspection is required, UDRs and firewall rules must explicitly direct supported traffic through the hub.
- NSGs provide subnet- or NIC-level traffic filtering.
- Private endpoints and private DNS will be used where appropriate for supported PaaS services.
- Public exposure is minimized and must be explicitly justified.

See [Hub-and-Spoke Network Design](../network/hub-spoke-network-design.md).

## 7. Terraform architecture

### Root modules

Each environment has a separate root configuration:

```text
environments/
├── dev/
├── staging/
└── prod/
```

Each root configuration composes reusable modules and has a distinct backend state key. Common infrastructure logic belongs in versioned modules under `modules/`.

### State management

- A separate bootstrap configuration creates the remote state storage foundation.
- The AzureRM backend stores state in an Azure Blob container.
- Blob lease locking is used by the AzureRM backend to coordinate state operations.
- State keys are separated by environment and, where useful, infrastructure layer.
- State access is restricted through Azure RBAC and network controls where practical.
- State files can contain sensitive values; state storage must be treated as sensitive data.

### Module principles

- Define clear inputs, outputs, and validation rules.
- Pin compatible Terraform and provider versions.
- Avoid hidden dependencies and unnecessary hard-coded values.
- Use stable resource addressing and predictable `for_each` keys.
- Document module purpose, assumptions, and examples.
- Add tests for important module behavior.

## 8. Security architecture

- Use Microsoft Entra ID identities and least-privilege Azure RBAC.
- Use workload identity federation for CI/CD rather than long-lived client secrets where feasible.
- Use managed identities for Azure service-to-service access.
- Store application or service secrets in Key Vault; do not commit secrets.
- Restrict management-plane and data-plane access separately.
- Apply NSGs and firewall policy based on explicit traffic requirements.
- Prefer private endpoints for supported PaaS services when the design requires private connectivity.
- Protect production resources with approvals and carefully selected deletion safeguards.

Terraform state may contain sensitive attributes even when variables are marked `sensitive`; access control and encryption remain essential.

## 9. Observability and governance

The target foundation includes:
- Log Analytics workspace.
- Azure Monitor diagnostic settings for selected resources.
- Activity Log visibility and alerting design.
- Resource tags for ownership, environment, project, and cost allocation.
- Azure Policy assignments for selected governance requirements.
- Resource locks only where their operational consequences are understood.

Diagnostic settings, retention, alert rules, and policy assignments will be configured deliberately; enabling them without a cost and operational plan is not sufficient.

## 10. Availability and recovery

- Use availability zones only for services and SKUs that support them in the selected region.
- Avoid describing a single-region deployment as disaster-recovery ready.
- Define backup requirements, retention, restore testing, and recovery objectives before enabling backup services.
- A secondary region and cross-region recovery are future design extensions, not assumed capabilities of the initial deployment.

## 11. Deployment lifecycle

1. Authenticate to Azure.
2. Bootstrap remote state storage.
3. Initialize the target environment backend.
4. Format, validate, and lint Terraform.
5. Run security and policy checks.
6. Generate and review a Terraform plan.
7. Approve changes according to environment policy.
8. Apply the reviewed plan.
9. Run post-deployment validation.
10. Record outputs, evidence, and operational changes.

## 12. Key assumptions and open design items

- Primary region: Central India (`centralindia`).
- Subscription model: one subscription for the initial portfolio implementation.
- Address ranges are reserved as documented in the IP allocation document.
- Azure service availability, quotas, SKU support, and regional pricing must be checked before deployment.
- Firewall, Bastion, NAT Gateway, and other billable components should be optional during development.
- Exact subnet sizing and service placement may be refined before Phase 2/3 implementation.

## 13. Acceptance criteria

The architecture is ready to move into implementation when:
- Network ranges do not overlap.
- Environment boundaries and state boundaries are documented.
- Required traffic flows and denied flows are identified.
- Cost-incurring optional services are identified.
- Naming and tagging rules are agreed.
- Authentication and state access patterns are documented.
- The architecture can be explained using a high-level diagram and detailed network specifications.
