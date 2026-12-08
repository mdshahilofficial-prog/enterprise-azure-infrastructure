rgs = {
  dev-rg = {
    name     = "dev-rg-westus"
    location = "westus"
    tags = {
      "env"        = "dev"
      "cost"       = "IT"
      "managed_by" = "terraform"
    }
  }
}
vnets = {
  "dev-vnet" = {
    name                = "dev-vnet-westus"
    location            = "westus"
    resource_group_name = "dev-rg-westus"
    address_space       = ["10.0.0.0/16"]
  }
}