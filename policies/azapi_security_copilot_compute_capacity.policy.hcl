# This module's default for where Security Copilot evaluates prompts: only in the location you choose.
# In an HCP Terraform or Terraform Enterprise policy set it checks every Microsoft.SecurityCopilot/capacities
# in a plan that is written with azapi_resource, whichever module or resource block it comes from.
policy {
  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = ">= 2.5.0, < 3.0.0"
    }
  }
}

resource_policy "azapi_resource" "security_copilot_capacity_stays_in_geo" {
  enforcement_level = "advisory"

  # Azure compares resource types without case.
  filter = core::startswith(core::lower(attrs.type), "microsoft.securitycopilot/capacities@")

  enforce {
    condition     = core::try(attrs.body.properties.crossGeoCompute, null) == "NotAllowed"
    error_message = "Set crossGeoCompute to NotAllowed, so that prompts are evaluated only in the location set in geo. Ignore this if you have decided that prompts may be evaluated anywhere in the world when that location is busy."
  }
}
