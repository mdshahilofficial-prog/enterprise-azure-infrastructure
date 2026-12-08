variable "rgs" {
  description = "This is the variable to create resource group"
  type = map(object({
    name     = string
    location = string
    tags     = map(string)
  }))
  default = {}

}