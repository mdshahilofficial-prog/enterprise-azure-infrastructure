# Naming and Tagging Standards

## 1. Purpose

This document defines consistent Azure resource naming and tagging conventions for the Enterprise Azure Infrastructure Automation project.

A naming standard improves resource identification, automation, troubleshooting, governance, and cost allocation.

## 2. Naming principles

- Use lowercase letters where Azure permits.
- Use hyphens as separators where supported.
- Include project, environment, region, and instance identifiers when useful.
- Keep names concise and meaningful.
- Follow each Azure resource type's character and length restrictions.
- Do not assume every Azure resource supports the same naming pattern.
- Check global uniqueness requirements for globally scoped services.

## 3. Standard naming pattern

General pattern:

```text
<resource-type>-<project>-<environment>-<region>-<instance>
```

Project code: `eai` (Enterprise Azure Infrastructure)

Environment codes:
- `hub` — shared hub resources
- `dev` — development
- `stg` — staging
- `prod` — production

Region code: `cin` — Central India

Instance: three-digit sequence such as `001`.

## 4. Resource naming examples

| Resource | Example |
|---|---|
| Resource Group | `rg-eai-dev-cin-001` |
| Hub Resource Group | `rg-eai-hub-cin-001` |
| Virtual Network | `vnet-eai-hub-cin-001` |
| Dev VNet | `vnet-eai-dev-cin-001` |
| Network Security Group | `nsg-eai-dev-cin-001` |
| Route Table | `rt-eai-dev-cin-001` |
| Azure Firewall | `afw-eai-hub-cin-001` |
| Public IP | `pip-eai-hub-cin-001` |
| NAT Gateway | `nat-eai-dev-cin-001` |
| Bastion | `bas-eai-hub-cin-001` |
| Key Vault | `kv-eai-prod-cin-001` plus uniqueness suffix if required |
| Log Analytics Workspace | `law-eai-hub-cin-001` |
| Storage Account | `steaiprod001` plus uniqueness suffix if required |

These are examples. Before implementation, validate every resource type's naming restrictions. Storage account names, for example, must be 3–24 characters, lowercase letters and numbers only, and globally unique. Key Vault names also have length, character, and uniqueness constraints.

## 5. Region codes

| Azure region | Code |
|---|---|
| Central India | `cin` |
| West India | `win` |
| South India | `sin` |

These are project-defined abbreviations, not official Azure region identifiers.

## 6. Required tags

Apply the following tags to resources that support Azure tags.

| Tag | Example | Purpose |
|---|---|---|
| `Project` | `enterprise-azure-infrastructure` | Project identification |
| `Environment` | `dev`, `staging`, `production`, `shared` | Environment classification |
| `ManagedBy` | `Terraform` | Management method |
| `Owner` | `DevOps` | Responsible team or role |
| `CostCenter` | `CC001` | Cost allocation placeholder |
| `Criticality` | `Low`, `Medium`, `High` | Operational importance |

Do not use a personal email address or sensitive personal information in tags.

## 7. Tagging rules

- Use consistent key spelling and casing.
- Use approved values for environment and criticality.
- Apply tags through reusable module inputs or a shared local value.
- Confirm which Azure resource types support tags.
- Do not assume tags automatically inherit from a resource group.
- Consider Azure Policy for tag requirements and inheritance where appropriate.
- Do not store secrets or sensitive data in tags.

## 8. Terraform implementation approach

Common naming and tagging logic should be centralized using locals or a small naming convention module.

Environment-specific values should be passed through variables. Avoid duplicating naming logic across every resource module.

Resource names must remain stable after deployment; changing a name may force resource replacement.

## 9. Review checklist

- Does the name identify the resource type?
- Is the environment clear?
- Is the region code consistent?
- Does the name satisfy the Azure resource provider's restrictions?
- Is global uniqueness required?
- Are all supported tags applied?
- Are tag values free of sensitive information?
