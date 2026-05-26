terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}

  # Azure for Students blocks auto-registration of resource providers
  # skip_provider_registration avoids permission errors on first apply
  skip_provider_registration = true

  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
}

# ---------------------------------------------------------------
# Variables — set these in terraform.tfvars (not committed to git)
# ---------------------------------------------------------------
variable "subscription_id" {
  description = "Your Azure subscription ID"
  type        = string
}

variable "tenant_id" {
  description = "Your Azure Entra tenant ID"
  type        = string
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "East US"
}

# ---------------------------------------------------------------
# Resource Group
# ---------------------------------------------------------------
resource "azurerm_resource_group" "lab" {
  name     = "terraform-lab-rg"
  location = var.location
}

# ---------------------------------------------------------------
# Virtual Network
# ---------------------------------------------------------------
resource "azurerm_virtual_network" "lab" {
  name                = "terraform-lab-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}

# ---------------------------------------------------------------
# Subnet
# ---------------------------------------------------------------
resource "azurerm_subnet" "lab" {
  name                 = "terraform-lab-subnet"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.0.1.0/24"]
}

# ---------------------------------------------------------------
# Outputs
# ---------------------------------------------------------------
output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "vnet_name" {
  value = azurerm_virtual_network.lab.name
}

output "subnet_name" {
  value = azurerm_subnet.lab.name
}
