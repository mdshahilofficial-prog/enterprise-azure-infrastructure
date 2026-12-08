variable "rgs" {
  description = "This is the variable to create resource group"
  type = map(object({
    name     = string
    location = string
    tags     = map(string)
  }))
  default = {}
}
variable "vnets" {
  description = "This is will create multiple vnets"
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    address_space       = list(string)
  }))
  default = {}
}