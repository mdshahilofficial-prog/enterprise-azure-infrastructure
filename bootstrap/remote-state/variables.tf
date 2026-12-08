variable "common_tags" {
  description = "Common tags applied to bootstrap resources"
  type        = map(string)

  default = {
    Project     = "Enterprise-Azure-Infrastructure"
    Environment = "Shared"
    ManagedBy   = "Terraform"
    Owner       = "DevOps-Team"
    CostCenter  = "Cloud-Infrastructure"
    Criticality = "High"
  }
}