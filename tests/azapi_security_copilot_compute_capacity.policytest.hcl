policytest {
  targets = ["azapi_security_copilot_compute_capacity.policy.hcl"]
}

locals {
  capacity = "Microsoft.SecurityCopilot/capacities@2024-11-01-preview"
}

# What the module builds when only the required inputs are given.
resource "azapi_resource" "module_defaults" {
  attrs = {
    type = local.capacity
    body = {
      properties = {
        numberOfUnits   = 1
        geo             = "UK"
        crossGeoCompute = "NotAllowed"
      }
    }
  }
}

resource "azapi_resource" "evaluated_anywhere" {
  expect_failure = true
  attrs = {
    type = local.capacity
    body = {
      properties = {
        numberOfUnits   = 1
        geo             = "UK"
        crossGeoCompute = "Allowed"
      }
    }
  }
}

resource "azapi_resource" "cross_geo_left_out" {
  expect_failure = true
  attrs = {
    type = local.capacity
    body = { properties = { numberOfUnits = 1, geo = "UK" } }
  }
}

resource "azapi_resource" "cross_geo_null" {
  expect_failure = true
  attrs = {
    type = local.capacity
    body = { properties = { numberOfUnits = 1, geo = "UK", crossGeoCompute = null } }
  }
}

# Azure takes the type in any case, and so does the policy.
resource "azapi_resource" "type_in_lower_case" {
  expect_failure = true
  attrs = {
    type = "microsoft.securitycopilot/capacities@2024-11-01-preview"
    body = { properties = { numberOfUnits = 1, geo = "UK", crossGeoCompute = "Allowed" } }
  }
}

# Other azapi resources are left alone.
resource "azapi_resource" "something_else" {
  attrs = {
    type = "Microsoft.Example/capacities@2024-11-01"
    body = { properties = { crossGeoCompute = "Allowed" } }
  }
}
