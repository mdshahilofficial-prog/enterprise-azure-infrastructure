# Enterprise Azure Infrastructure Automation

A production-oriented Infrastructure as Code (IaC) portfolio project that designs and provisions a secure, modular, governed, and repeatable Azure landing-zone foundation using Terraform.

> **Project scope:** Azure infrastructure foundation only. Application code and application deployment are intentionally out of scope.

## Project objectives

- Build reusable Terraform modules for common Azure infrastructure components.
- Establish isolated Dev, Staging, and Production configurations.
- Implement a secure remote Terraform backend with Azure Blob Storage state locking.
- Design a hub-and-spoke network with centralized shared services and controlled connectivity.
- Apply identity, network security, governance, monitoring, and backup principles.
- Automate validation, security scanning, planning, approvals, and deployment through CI/CD.
- Document architecture decisions, deployment procedures, operational considerations, and cost controls.

## Architecture at a glance

- **Cloud:** Microsoft Azure
- **Primary region:** Central India (`centralindia`)
- **Subscription model:** One subscription for the initial portfolio implementation
- **Network topology:** Hub-and-spoke
- **Environments:** Dev, Staging, Production
- **IaC:** Terraform with AzureRM provider
- **State:** Azure Blob Storage backend, separate state key per environment and layer
- **Local authentication:** Azure CLI
- **CI/CD authentication:** Microsoft Entra ID workload identity federation (OIDC), where supported

See:
- [Architecture overview](docs/architecture/architecture-overview.md)
- [Project objectives and requirements](docs/project-objectives-requirements.md)
- [Hub-and-spoke network design](docs/network/hub-spoke-network-design.md)
- [IP address allocation](docs/network/ip-address-allocation.md)
- [Naming and tagging standards](docs/standards/naming-tagging-conventions.md)
- [Architecture decisions](docs/architecture/architecture-decisions.md)

## Repository layout

```text
enterprise-azure-infrastructure/
├── bootstrap/
│   └── remote-state/
├── modules/
│   ├── resource-group/
│   ├── networking/
│   ├── vnet-peering/
│   ├── network-security/
│   ├── firewall/
│   ├── bastion/
│   ├── nat-gateway/
│   ├── compute/
│   ├── storage/
│   ├── key-vault/
│   └── monitoring/
├── environments/
│   ├── dev/
│   ├── staging/
│   └── prod/
├── policies/
├── pipelines/
│   ├── azure-pipelines/
│   └── github-actions/
├── scripts/
├── tests/
├── docs/
│   ├── architecture/
│   ├── network/
│   ├── standards/
│   └── deployment/
├── .gitignore
├── README.md
└── LICENSE
```

The repository structure is an intended target. Directories and modules will be added as their implementation begins; empty folders do not represent completed functionality.

## Planned capabilities

| Area | Planned implementation |
|---|---|
| Terraform foundations | Version constraints, provider configuration, reusable modules |
| State management | Azure Storage backend, blob lease locking, separate state keys |
| Networking | Hub and spokes, subnets, NSGs, peering, route tables |
| Connectivity | Optional Azure Firewall, Bastion, NAT Gateway |
| Security | Managed identities, RBAC, Key Vault, private access patterns |
| Governance | Tags, Azure Policy initiatives/assignments, resource locks where appropriate |
| Observability | Log Analytics workspace and Azure Monitor integration |
| Resilience | Zone-aware designs where supported; documented backup and recovery options |
| CI/CD | Format, validate, lint, security scan, plan, approval, apply |
| Quality | Terraform tests and post-deployment checks |

## Deployment principles

1. Review the architecture and prerequisites before deployment.
2. Bootstrap the remote state backend separately from the infrastructure that consumes it.
3. Use least-privilege identity and role assignments.
4. Run formatting, validation, linting, and security checks before planning.
5. Review Terraform plans before applying.
6. Require explicit approval for production changes.
7. Avoid storing secrets in source control, Terraform variables, or state unless protected appropriately.
8. Destroy temporary or cost-incurring resources when they are not required.

## Important cost and safety note

Azure Firewall, Bastion, NAT Gateway, public IP addresses, Log Analytics ingestion, backup storage, and some networking services can incur ongoing charges. The project will use optional deployment flags and a documented cost review. A Terraform `destroy` operation can remove infrastructure and data; always inspect the plan and protect critical resources.

## Status

**Current phase:** Phase 1 — Architecture and documentation.

This repository is a learning and portfolio project. Production suitability must be established through security review, testing, operational validation, and organization-specific requirements; it is not implied by the project name.
