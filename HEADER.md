<!--
  Keep the title and badges OUTSIDE the centered <div>: the Terraform Registry's markdown renderer
  does not parse markdown inside an HTML block, so a # heading or [![badge]] in the div renders as
  literal text on the registry. Only the logo (HTML) goes in the div.
-->
<div align="center">
  <a href="https://libredevops.org">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://libredevops.org/assets/libre-devops-white.png">
      <img alt="Libre DevOps" src="https://libredevops.org/assets/libre-devops-black.png" width="300">
    </picture>
  </a>
</div>

# Terraform AzAPI Security Copilot Compute Capacity

Microsoft Security Copilot compute capacities (billable SCUs), map-driven through azapi, with
first-class overage and data-residency controls and cost checks on every plan.

[![CI](https://github.com/libre-devops/terraform-azapi-security-copilot-compute-capacity/actions/workflows/ci.yml/badge.svg)](https://github.com/libre-devops/terraform-azapi-security-copilot-compute-capacity/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/libre-devops/terraform-azapi-security-copilot-compute-capacity?sort=semver&label=release)](https://github.com/libre-devops/terraform-azapi-security-copilot-compute-capacity/releases/latest)
[![Terraform Registry](https://img.shields.io/badge/registry-libre--devops-7B42BC?logo=terraform&logoColor=white)](https://registry.terraform.io/namespaces/libre-devops)
[![License](https://img.shields.io/github/license/libre-devops/terraform-azapi-security-copilot-compute-capacity)](./LICENSE)

---

## Overview

`Microsoft.SecurityCopilot/capacities` has no azurerm resource, so the module drives it through
azapi. One map entry per capacity, keyed by resource name.

**COST, first-class**: the provisioned baseline (`number_of_units`) bills per SCU-hour for every
hour the capacity EXISTS, used or not. The cost lever is capacity lifetime, not prompt volume:
apply it last, destroy it first. Overage is optional and OMITTED from the request unless
configured; overage units bill only for usage above the baseline, at the higher pay-as-you-go
rate, so they are a throttling safety valve rather than a cost saver. `Limited` overage requires a
bound; `Unlimited` overage and cross-geo compute are legal but each trips an informational `check`
on every plan, so neither is ever a surprise.

**Residency, explicit**: `geo` pins where evaluation happens (EU, US or UK);
`cross_geo_compute = "NotAllowed"` (the default) keeps it strict.

The capacity is the deployment half of Security Copilot only. Runtime prompting is delegated
on-behalf-of by platform design (no application permission exists for the Graph data plane today),
so automation prompts through the first-party `securitycopilot` Logic Apps connector, not through
Terraform.

## Usage

```hcl
module "security_copilot_capacity" {
  source  = "libre-devops/security-copilot-compute-capacity/azapi"
  version = "~> 2.0"

  resource_group_id = module.rg.ids["rg-ldo-uks-prd-001"]
  location          = "uksouth"
  tags              = module.tags.tags

  compute_capacities = {
    "sccapldouksprd01" = {
      geo             = "UK"
      number_of_units = 1
      overage_state   = "Limited"
      overage_amount  = 1
    }
  }
}
```

## Examples

- [`examples/minimal`](./examples/minimal) - one capacity on defaults: 1 SCU, strict residency, no
  overage.
- [`examples/complete`](./examples/complete) - limited overage with a bound, module and
  per-capacity tags, and the exported properties as outputs.

**The examples bill when applied.** There is deliberately NO live self-test in CI: verification is
the mocked `terraform test` suite plus the offline gates, and the live proof is a deliberate,
human-attended window in a consuming estate. If you apply an example yourself, destroy it in the
same sitting.

## Terraform policy

[`policies`](./policies) holds [Terraform policies](https://developer.hashicorp.com/terraform/policy) for
the resources this module manages. In an HCP Terraform or Terraform Enterprise policy set they check
every plan, whichever module or resource block a resource comes from.

| Policy | Resource | What it asks for |
|--------|----------|------------------|
| `security_copilot_capacity_stays_in_geo` | `azapi_resource` | Set `crossGeoCompute` to NotAllowed, so that prompts are evaluated only in the location set in geo. Ignore this if you have decided that prompts may be evaluated anywhere in the world when that location is busy. |

They warn and never stop a run, and the module works the same without them. To use them, copy the
folder at a release tag into the repository behind your policy set, and raise `enforcement_level` on
the ones that should stop a run. They need Terraform 1.17 or later. `just policy` checks them with
[`tfpolicy`](https://developer.hashicorp.com/terraform/policy/install), and the
[Terraform policy standards](https://libredevops.org/docs/documents/terraform-policy-standards) say how
they are written.

## Developing

Local work needs **PowerShell 7+** and **[`just`](https://github.com/casey/just)**, because the recipes
wrap the [LibreDevOpsHelpers](https://www.powershellgallery.com/packages/LibreDevOpsHelpers)
PowerShell module (the same engine the `libre-devops/terraform-azure` action runs in CI). Install
just with `brew install just`, or `uv tool add rust-just` then `uv run just <recipe>`.

Run `just` to list recipes: `just update-ldo-pwsh`, `just validate`, `just scan`,
`just pwsh-analyze`, `just test`, `just policy` (the Terraform policies and their tests; needs
tfpolicy), and `just docs`. The `plan`/`apply`/`destroy`/`e2e` recipes exist but REMEMBER THE BILL:
an applied example provisions real SCUs, so `just e2e` (apply then always destroy) is the only sane
live shape, run deliberately and attended. Releasing is also `just`:
`just increment-release [patch|minor|major]` bumps, tags, and publishes a GitHub release, and the
Terraform Registry picks up the tag.

## Security scan exceptions

This module is scanned with [Trivy](https://github.com/aquasecurity/trivy); HIGH and CRITICAL
findings fail the build. Any waiver is a deliberate, reviewed decision, never a way to quiet a
finding that should be fixed. Waivers live in [`.trivyignore.yaml`](./.trivyignore.yaml) (the
machine-applied source of truth, passed to Trivy with `--ignorefile`) and are mirrored in the table
below so the reason is auditable.

| Trivy ID | Resource | Finding | Justification |
|----------|----------|---------|---------------|
| _None_   |          |         |               |

To add an exception: add an entry to `.trivyignore.yaml` (`id`, optional `paths` to scope it, and a
`statement` recording why), then add a matching row here. Both the file and this table are reviewed
in the pull request.

## Reference

The Requirements, Providers, Inputs, Outputs, and Resources below are generated by `terraform-docs`.
