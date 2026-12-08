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