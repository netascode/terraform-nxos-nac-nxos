<!-- BEGIN_TF_DOCS -->
# Terraform Network-as-Code Cisco NX-OS Module

A Terraform module to configure Cisco NX-OS devices using [Network as Code](https://netascode.cisco.com). The desired configuration of one or more switches is described in YAML and translated by the module into [NX-OS provider](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest) resources, which are applied via NX-API.

## Documentation

- [Introduction](https://netascode.cisco.com/docs/start/nxos/introduction/): concepts and architecture
- [First Steps](https://netascode.cisco.com/docs/start/nxos/first_steps/): step-by-step guide from a single switch to multi-device deployments
- [Data Model Reference](https://netascode.cisco.com/docs/data_models/nxos/overview/): all supported YAML attributes including types, ranges and examples
- [Supported Features](https://netascode.cisco.com/docs/data_models/nxos/features/)
- [Changelog](https://netascode.cisco.com/docs/changelogs/nxos/changelog/) and [Tested Versions](https://netascode.cisco.com/docs/changelogs/nxos/tested_versions/)

## Prerequisites

- NX-API enabled on each device (`feature nxapi`)
- Device credentials provided via the `NXOS_USERNAME` and `NXOS_PASSWORD` environment variables

## Usage

This module supports an inventory driven approach, where a complete NX-OS configuration or parts of it are either modeled in one or more YAML files (`yaml_files`, `yaml_directories`), passed as YAML strings (`yaml_strings`), e.g. from another module, or natively using Terraform variables (`model`). [File templates](https://netascode.cisco.com/docs/data_models/nxos/inventory/template/) (`*.tftpl`) are loaded from the same YAML inputs.

Configuration is defined per device under `nxos.devices`. Settings shared across devices can be defined once using [global](https://netascode.cisco.com/docs/data_models/nxos/inventory/global/) configuration, [device groups](https://netascode.cisco.com/docs/data_models/nxos/inventory/device_group/), [templates](https://netascode.cisco.com/docs/data_models/nxos/inventory/template/), [template instances](https://netascode.cisco.com/docs/data_models/nxos/inventory/template_instance/) and [interface groups](https://netascode.cisco.com/docs/data_models/nxos/inventory/interface_group/). The `managed_devices` and `managed_device_groups` variables can be used to limit which devices are managed by a Terraform run.

## Examples

Configuring an NX-OS system configuration using YAML (see the [system data model](https://netascode.cisco.com/docs/data_models/nxos/system/system/) for all available attributes):

#### `system.nac.yaml`

```yaml
nxos:
  devices:
    - name: Switch1
      url: https://1.2.3.4
      configuration:
        system:
          hostname: Switch1
          mtu: 9216
```

#### `main.tf`

```hcl
module "nxos" {
  source  = "netascode/nac-nxos/nxos"
  version = ">= 0.1.0"

  yaml_files = ["system.nac.yaml"]
}
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_local"></a> [local](#requirement\_local) | >= 2.7.0, < 3.0.0 |
| <a name="requirement_nxos"></a> [nxos](#requirement\_nxos) | ~> 0.24.1 |
| <a name="requirement_utils"></a> [utils](#requirement\_utils) | >= 2.8.0, < 3.0.0 |
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_managed_device_groups"></a> [managed\_device\_groups](#input\_managed\_device\_groups) | List of device group names to be managed. By default all device groups will be managed. | `list(string)` | `[]` | no |
| <a name="input_managed_devices"></a> [managed\_devices](#input\_managed\_devices) | List of device names to be managed. By default all devices will be managed. | `list(string)` | `[]` | no |
| <a name="input_model"></a> [model](#input\_model) | As an alternative to YAML files, a native Terraform data structure can be provided as well. | `map(any)` | `{}` | no |
| <a name="input_save_config"></a> [save\_config](#input\_save\_config) | Write changes to startup-config on all devices. | `bool` | `false` | no |
| <a name="input_write_model_file"></a> [write\_model\_file](#input\_write\_model\_file) | Write the rendered data model to a single YAML file, e.g. for validation, testing and troubleshooting. Value is a path relative to the root module. Set to an empty string to disable. | `string` | `"model.yaml"` | no |
| <a name="input_yaml_directories"></a> [yaml\_directories](#input\_yaml\_directories) | List of paths to YAML directories. Data model files (`*.yml`, `*.yaml`) are merged into the data model, file templates (`*.tftpl`) are made available to templates of type `file`. | `list(string)` | `[]` | no |
| <a name="input_yaml_files"></a> [yaml\_files](#input\_yaml\_files) | List of paths to YAML files. Data model files are merged into the data model, file templates (`*.tftpl`) are made available to templates of type `file`. | `list(string)` | `[]` | no |
| <a name="input_yaml_strings"></a> [yaml\_strings](#input\_yaml\_strings) | List of YAML strings, merged into the data model after the YAML files, e.g. a data model rendered by another module. | `list(string)` | `[]` | no |
## Outputs

No outputs.
## Resources

| Name | Type |
|------|------|
| [local_sensitive_file.model](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/sensitive_file) | resource |
| [nxos_access_list.access_list](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/access_list) | resource |
| [nxos_analytics.analytics](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/analytics) | resource |
| [nxos_bfd.bfd](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/bfd) | resource |
| [nxos_bgp.bgp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/bgp) | resource |
| [nxos_bridge_domain.bridge_domain](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/bridge_domain) | resource |
| [nxos_cli.cli_0](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_1](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_2](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_3](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_4](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_5](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_6](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_7](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_8](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_9](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_0](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_1](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_2](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_3](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_4](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_5](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_6](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_7](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_8](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_cli.cli_pre_9](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/cli) | resource |
| [nxos_default_qos.default_qos](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/default_qos) | resource |
| [nxos_dhcp.dhcp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/dhcp) | resource |
| [nxos_eem.eem](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/eem) | resource |
| [nxos_eigrp.eigrp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/eigrp) | resource |
| [nxos_epbr.epbr](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/epbr) | resource |
| [nxos_esg.esg](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/esg) | resource |
| [nxos_evpn.evpn](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/evpn) | resource |
| [nxos_feature.feature](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/feature) | resource |
| [nxos_hardware_telemetry.hardware_telemetry](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/hardware_telemetry) | resource |
| [nxos_hmm.hmm](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/hmm) | resource |
| [nxos_hsrp.hsrp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/hsrp) | resource |
| [nxos_icmpv4.icmpv4](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/icmpv4) | resource |
| [nxos_icmpv6.icmpv6](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/icmpv6) | resource |
| [nxos_igmp.igmp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/igmp) | resource |
| [nxos_igmp_snooping.igmp_snooping](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/igmp_snooping) | resource |
| [nxos_ipv4.ipv4](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/ipv4) | resource |
| [nxos_ipv6.ipv6](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/ipv6) | resource |
| [nxos_isis.isis](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/isis) | resource |
| [nxos_keychain.keychain](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/keychain) | resource |
| [nxos_logging.logging](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/logging) | resource |
| [nxos_loopback_interface.loopback_interface](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/loopback_interface) | resource |
| [nxos_macsec.macsec](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/macsec) | resource |
| [nxos_management_interface.management_interface](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/management_interface) | resource |
| [nxos_msdp.msdp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/msdp) | resource |
| [nxos_netflow.netflow](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/netflow) | resource |
| [nxos_network_qos.network_qos](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/network_qos) | resource |
| [nxos_ntp.ntp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/ntp) | resource |
| [nxos_nvo.evpn_multihoming](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/nvo) | resource |
| [nxos_nvo.evpn_multisite_border_gateway](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/nvo) | resource |
| [nxos_nvo.nvo](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/nvo) | resource |
| [nxos_ospf.ospf](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/ospf) | resource |
| [nxos_ospfv3.ospfv3](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/ospfv3) | resource |
| [nxos_physical_interface.physical_interface](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/physical_interface) | resource |
| [nxos_pim.pim](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/pim) | resource |
| [nxos_platform.platform](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/platform) | resource |
| [nxos_poe.poe](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/poe) | resource |
| [nxos_port_channel_interface.ethernet_segment](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/port_channel_interface) | resource |
| [nxos_port_channel_interface.member](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/port_channel_interface) | resource |
| [nxos_port_channel_interface.port_channel_interface](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/port_channel_interface) | resource |
| [nxos_ptp.ptp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/ptp) | resource |
| [nxos_queuing_qos.queuing_qos](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/queuing_qos) | resource |
| [nxos_route_policy.route_policy](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/route_policy) | resource |
| [nxos_save_config.save_config](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/save_config) | resource |
| [nxos_segment_routing.segment_routing](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/segment_routing) | resource |
| [nxos_sla.sla](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/sla) | resource |
| [nxos_snmp.snmp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/snmp) | resource |
| [nxos_span.span](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/span) | resource |
| [nxos_spanning_tree.spanning_tree](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/spanning_tree) | resource |
| [nxos_subinterface.subinterface](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/subinterface) | resource |
| [nxos_svi_interface.svi_interface](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/svi_interface) | resource |
| [nxos_system.system](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/system) | resource |
| [nxos_telemetry.telemetry](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/telemetry) | resource |
| [nxos_track.track](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/track) | resource |
| [nxos_user_management.user_management](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/user_management) | resource |
| [nxos_vpc.vpc](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/vpc) | resource |
| [nxos_vrf.vrf](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/vrf) | resource |
| [nxos_vrrp.vrrp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/vrrp) | resource |
| [nxos_vrrpv3.vrrpv3](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/vrrpv3) | resource |
| [nxos_vtp.vtp](https://registry.terraform.io/providers/CiscoDevNet/nxos/latest/docs/resources/vtp) | resource |
## Modules

No modules.
<!-- END_TF_DOCS -->