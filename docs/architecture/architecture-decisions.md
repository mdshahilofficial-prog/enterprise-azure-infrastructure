# Architecture Decision Records

This document records the initial architectural decisions for the project. Decisions may be revised when new technical constraints or implementation evidence emerges.

## ADR-001: Use Microsoft Azure as the cloud platform

**Status:** Accepted

**Decision:** Use Microsoft Azure and the AzureRM Terraform provider.

**Rationale:** The project is intended to demonstrate Azure infrastructure design and Terraform automation skills.

**Consequences:** Azure service availability, provider version compatibility, quotas, pricing, and regional limitations must be checked before deployment.

## ADR-002: Use a hub-and-spoke network topology

**Status:** Accepted

**Decision:** Create one shared hub VNet and separate Dev, Staging, and Production spoke VNets.

**Rationale:** Separates shared network capabilities from environment workloads and provides a foundation for controlled traffic inspection.

**Consequences:** VNet peering is non-transitive. Centralized routing requires deliberate UDR, firewall, and return-path configuration.

## ADR-003: Use separate root configurations and state keys

**Status:** Accepted

**Decision:** Maintain separate Terraform root configurations for Dev, Staging, and Production, with distinct remote backend keys.

**Rationale:** Provides clearer configuration, deployment, and state separation than relying on CLI workspaces alone.

**Consequences:** State access still depends on storage account/container RBAC and identity controls. Separate keys in one storage account do not create a strong security boundary by themselves.

## ADR-004: Bootstrap remote state separately

**Status:** Accepted

**Decision:** Provision the state storage foundation using a separate bootstrap configuration.

**Rationale:** The backend must exist before the main Terraform configurations can initialize against it.

**Consequences:** Bootstrap resources have a separate lifecycle and must be protected. Recovery instructions are required.

## ADR-005: Use one subscription for the initial portfolio implementation

**Status:** Accepted for portfolio scope

**Decision:** Begin with a single Azure subscription.

**Rationale:** Keeps the project practical to build and demonstrate in a personal learning environment.

**Consequences:** This is not equivalent to enterprise subscription isolation. A production organization may use separate subscriptions and management groups for environments or workloads.

## ADR-006: Make high-cost network services optional

**Status:** Accepted

**Decision:** Azure Firewall, Bastion, and NAT Gateway are configurable and not automatically deployed in every development run.

**Rationale:** These services can incur ongoing costs.

**Consequences:** The project must document and test the selected network path for each deployment mode. Optional does not mean omitted from architecture or security evaluation.

## ADR-007: Use Central India as the initial region

**Status:** Accepted provisionally

**Decision:** Use Azure region `centralindia` for the initial deployment.

**Rationale:** It is a reasonable initial region for an India-based portfolio deployment.

**Consequences:** Check the current availability of each required service/SKU, quota, availability-zone support, and pricing before provisioning. Region selection can be revisited before deployment.

## ADR-008: Use Azure CLI locally and OIDC for CI/CD

**Status:** Accepted

**Decision:** Use Azure CLI authentication for local development and Microsoft Entra workload identity federation for CI/CD where supported.

**Rationale:** Avoids embedding long-lived credentials in source code or pipeline variables.

**Consequences:** Entra application/federated credential configuration and least-privilege role assignments must be implemented and documented.
