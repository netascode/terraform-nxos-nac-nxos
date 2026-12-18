locals {
  dhcp_relay_interfaces_map = { for device in local.devices : device.name =>
    { for item in local.dhcp_relay_interfaces : item.interface_id => {
      information_trusted   = try(item.ip_dhcp_relay_information_trusted, null)
      smart_relay           = try(item.ip_dhcp_relay_smart_relay, null)
      subnet_broadcast      = try(item.ip_dhcp_relay_subnet_broadcast, null)
      options               = try(item.ip_dhcp_relay_information_option, null) == null ? null : (try(item.ip_dhcp_relay_information_option) ? "relay-info" : "none")
      subnet_selection      = try(item.ip_dhcp_relay_source_subnet, null)
      v6_smart_relay        = try(item.ipv6_dhcp_smart_relay, null)
      source_interface      = try(item.ip_dhcp_relay_source_interface_type, null) != null ? "${local.intf_prefix_map[try(item.ip_dhcp_relay_source_interface_type)]}${try(item.ip_dhcp_relay_source_interface_id, "")}" : null
      ipv6_source_interface = try(item.ipv6_dhcp_relay_source_interface_type, null) != null ? "${local.intf_prefix_map[try(item.ipv6_dhcp_relay_source_interface_type)]}${try(item.ipv6_dhcp_relay_source_interface_id, "")}" : null
      addresses             = length(try(item.ip_dhcp_relay_addresses, [])) > 0 ? { for addr in item.ip_dhcp_relay_addresses : "${try(addr.vrf, "!unspecified")};${addr.address}" => {} } : null
      ipv6_addresses        = length(try(item.ipv6_dhcp_relay_addresses, [])) > 0 ? { for addr in item.ipv6_dhcp_relay_addresses : "${try(addr.vrf, "!unspecified")};${addr.address};unspecified" => {} } : null
    } if item.device == device.name }
  }
  dhcp_l2_interfaces = { for device in local.devices : device.name => concat(
    [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
      interface_id                     = "eth${int.id}"
      dhcp_snooping_trust              = try(int.ip.dhcp_snooping_trust, null)
      arp_inspection_trust             = try(int.ip.arp_inspection_trust, null)
      verify_source_dhcp_snooping_vlan = try(int.ip.verify_source_dhcp_snooping_vlan, null)
    }],
    [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
      interface_id                     = "po${int.id}"
      dhcp_snooping_trust              = try(int.ip.dhcp_snooping_trust, null)
      arp_inspection_trust             = try(int.ip.arp_inspection_trust, null)
      verify_source_dhcp_snooping_vlan = try(int.ip.verify_source_dhcp_snooping_vlan, null)
    }],
  ) }
  dhcp_snooping_interfaces_map = { for device in local.devices : device.name =>
    { for int in local.dhcp_l2_interfaces[device.name] : int.interface_id => {
      trust = int.dhcp_snooping_trust
    } if int.dhcp_snooping_trust != null }
  }
  dhcp_dai_interfaces_map = { for device in local.devices : device.name =>
    { for int in local.dhcp_l2_interfaces[device.name] : int.interface_id => {
      trust = int.arp_inspection_trust
    } if int.arp_inspection_trust != null }
  }
  dhcp_ip_source_guard_interfaces_map = { for device in local.devices : device.name =>
    { for int in local.dhcp_l2_interfaces[device.name] : int.interface_id => {
      ip_source_guard = int.verify_source_dhcp_snooping_vlan
    } if int.verify_source_dhcp_snooping_vlan != null }
  }
  dai_log_type_map = {
    "permit" = "permit"
    "all"    = "all"
    "none"   = "inone"
  }
  dhcp_relay_interfaces = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device                                = device.name
        interface_id                          = "eth${int.id}"
        ip_dhcp_relay_addresses               = try(int.ip.dhcp_relay_addresses, [])
        ip_dhcp_relay_information_trusted     = try(int.ip.dhcp_relay_information_trusted, null)
        ip_dhcp_relay_smart_relay             = try(int.ip.dhcp_relay_smart_relay, null)
        ip_dhcp_relay_subnet_broadcast        = try(int.ip.dhcp_relay_subnet_broadcast, null)
        ip_dhcp_relay_information_option      = try(int.ip.dhcp_relay_information_option, null)
        ip_dhcp_relay_source_subnet           = try(int.ip.dhcp_relay_source_subnet, null)
        ip_dhcp_relay_source_interface_type   = try(int.ip.dhcp_relay_source_interface_type, null)
        ip_dhcp_relay_source_interface_id     = try(int.ip.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_smart_relay                 = try(int.ipv6.dhcp_smart_relay, null)
        ipv6_dhcp_relay_source_interface_type = try(int.ipv6.dhcp_relay_source_interface_type, null)
        ipv6_dhcp_relay_source_interface_id   = try(int.ipv6.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_relay_addresses             = try(int.ipv6.dhcp_relay_addresses, [])
      } if try(int.ip.dhcp_relay_addresses, null) != null || try(int.ip.dhcp_relay_information_trusted, null) != null || try(int.ip.dhcp_relay_smart_relay, null) != null || try(int.ip.dhcp_relay_subnet_broadcast, null) != null || try(int.ip.dhcp_relay_information_option, null) != null || try(int.ip.dhcp_relay_source_subnet, null) != null || try(int.ip.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_smart_relay, null) != null || try(int.ipv6.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_relay_addresses, null) != null],
      flatten([for int in try(local.device_config[device.name].interfaces.ethernets, []) :
        [for sub in try(int.subinterfaces, []) : {
          device                                = device.name
          interface_id                          = "eth${int.id}.${sub.id}"
          ip_dhcp_relay_addresses               = try(sub.ip.dhcp_relay_addresses, [])
          ip_dhcp_relay_information_trusted     = try(sub.ip.dhcp_relay_information_trusted, null)
          ip_dhcp_relay_smart_relay             = try(sub.ip.dhcp_relay_smart_relay, null)
          ip_dhcp_relay_subnet_broadcast        = try(sub.ip.dhcp_relay_subnet_broadcast, null)
          ip_dhcp_relay_information_option      = try(sub.ip.dhcp_relay_information_option, null)
          ip_dhcp_relay_source_subnet           = try(sub.ip.dhcp_relay_source_subnet, null)
          ip_dhcp_relay_source_interface_type   = try(sub.ip.dhcp_relay_source_interface_type, null)
          ip_dhcp_relay_source_interface_id     = try(sub.ip.dhcp_relay_source_interface_id, null)
          ipv6_dhcp_smart_relay                 = try(sub.ipv6.dhcp_smart_relay, null)
          ipv6_dhcp_relay_source_interface_type = try(sub.ipv6.dhcp_relay_source_interface_type, null)
          ipv6_dhcp_relay_source_interface_id   = try(sub.ipv6.dhcp_relay_source_interface_id, null)
          ipv6_dhcp_relay_addresses             = try(sub.ipv6.dhcp_relay_addresses, [])
        } if try(sub.ip.dhcp_relay_addresses, null) != null || try(sub.ip.dhcp_relay_information_trusted, null) != null || try(sub.ip.dhcp_relay_smart_relay, null) != null || try(sub.ip.dhcp_relay_subnet_broadcast, null) != null || try(sub.ip.dhcp_relay_information_option, null) != null || try(sub.ip.dhcp_relay_source_subnet, null) != null || try(sub.ip.dhcp_relay_source_interface_type, null) != null || try(sub.ipv6.dhcp_smart_relay, null) != null || try(sub.ipv6.dhcp_relay_source_interface_type, null) != null || try(sub.ipv6.dhcp_relay_addresses, null) != null]
      ]),
      [for int in try(local.device_config[device.name].interfaces.vlans, []) : {
        device                                = device.name
        interface_id                          = "vlan${int.id}"
        ip_dhcp_relay_addresses               = try(int.ip.dhcp_relay_addresses, [])
        ip_dhcp_relay_information_trusted     = try(int.ip.dhcp_relay_information_trusted, null)
        ip_dhcp_relay_smart_relay             = try(int.ip.dhcp_relay_smart_relay, null)
        ip_dhcp_relay_subnet_broadcast        = try(int.ip.dhcp_relay_subnet_broadcast, null)
        ip_dhcp_relay_information_option      = try(int.ip.dhcp_relay_information_option, null)
        ip_dhcp_relay_source_subnet           = try(int.ip.dhcp_relay_source_subnet, null)
        ip_dhcp_relay_source_interface_type   = try(int.ip.dhcp_relay_source_interface_type, null)
        ip_dhcp_relay_source_interface_id     = try(int.ip.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_smart_relay                 = try(int.ipv6.dhcp_smart_relay, null)
        ipv6_dhcp_relay_source_interface_type = try(int.ipv6.dhcp_relay_source_interface_type, null)
        ipv6_dhcp_relay_source_interface_id   = try(int.ipv6.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_relay_addresses             = try(int.ipv6.dhcp_relay_addresses, [])
      } if try(int.ip.dhcp_relay_addresses, null) != null || try(int.ip.dhcp_relay_information_trusted, null) != null || try(int.ip.dhcp_relay_smart_relay, null) != null || try(int.ip.dhcp_relay_subnet_broadcast, null) != null || try(int.ip.dhcp_relay_information_option, null) != null || try(int.ip.dhcp_relay_source_subnet, null) != null || try(int.ip.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_smart_relay, null) != null || try(int.ipv6.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_relay_addresses, null) != null],
      [for int in try(local.device_config[device.name].interfaces.loopbacks, []) : {
        device                                = device.name
        interface_id                          = "lo${int.id}"
        ip_dhcp_relay_addresses               = try(int.ip.dhcp_relay_addresses, [])
        ip_dhcp_relay_information_trusted     = try(int.ip.dhcp_relay_information_trusted, null)
        ip_dhcp_relay_smart_relay             = try(int.ip.dhcp_relay_smart_relay, null)
        ip_dhcp_relay_subnet_broadcast        = try(int.ip.dhcp_relay_subnet_broadcast, null)
        ip_dhcp_relay_information_option      = try(int.ip.dhcp_relay_information_option, null)
        ip_dhcp_relay_source_subnet           = try(int.ip.dhcp_relay_source_subnet, null)
        ip_dhcp_relay_source_interface_type   = try(int.ip.dhcp_relay_source_interface_type, null)
        ip_dhcp_relay_source_interface_id     = try(int.ip.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_smart_relay                 = try(int.ipv6.dhcp_smart_relay, null)
        ipv6_dhcp_relay_source_interface_type = try(int.ipv6.dhcp_relay_source_interface_type, null)
        ipv6_dhcp_relay_source_interface_id   = try(int.ipv6.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_relay_addresses             = try(int.ipv6.dhcp_relay_addresses, [])
      } if try(int.ip.dhcp_relay_addresses, null) != null || try(int.ip.dhcp_relay_information_trusted, null) != null || try(int.ip.dhcp_relay_smart_relay, null) != null || try(int.ip.dhcp_relay_subnet_broadcast, null) != null || try(int.ip.dhcp_relay_information_option, null) != null || try(int.ip.dhcp_relay_source_subnet, null) != null || try(int.ip.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_smart_relay, null) != null || try(int.ipv6.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_relay_addresses, null) != null],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device                                = device.name
        interface_id                          = "po${int.id}"
        ip_dhcp_relay_addresses               = try(int.ip.dhcp_relay_addresses, [])
        ip_dhcp_relay_information_trusted     = try(int.ip.dhcp_relay_information_trusted, null)
        ip_dhcp_relay_smart_relay             = try(int.ip.dhcp_relay_smart_relay, null)
        ip_dhcp_relay_subnet_broadcast        = try(int.ip.dhcp_relay_subnet_broadcast, null)
        ip_dhcp_relay_information_option      = try(int.ip.dhcp_relay_information_option, null)
        ip_dhcp_relay_source_subnet           = try(int.ip.dhcp_relay_source_subnet, null)
        ip_dhcp_relay_source_interface_type   = try(int.ip.dhcp_relay_source_interface_type, null)
        ip_dhcp_relay_source_interface_id     = try(int.ip.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_smart_relay                 = try(int.ipv6.dhcp_smart_relay, null)
        ipv6_dhcp_relay_source_interface_type = try(int.ipv6.dhcp_relay_source_interface_type, null)
        ipv6_dhcp_relay_source_interface_id   = try(int.ipv6.dhcp_relay_source_interface_id, null)
        ipv6_dhcp_relay_addresses             = try(int.ipv6.dhcp_relay_addresses, [])
      } if try(int.ip.dhcp_relay_addresses, null) != null || try(int.ip.dhcp_relay_information_trusted, null) != null || try(int.ip.dhcp_relay_smart_relay, null) != null || try(int.ip.dhcp_relay_subnet_broadcast, null) != null || try(int.ip.dhcp_relay_information_option, null) != null || try(int.ip.dhcp_relay_source_subnet, null) != null || try(int.ip.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_smart_relay, null) != null || try(int.ipv6.dhcp_relay_source_interface_type, null) != null || try(int.ipv6.dhcp_relay_addresses, null) != null],
      flatten([for int in try(local.device_config[device.name].interfaces.port_channels, []) :
        [for sub in try(int.subinterfaces, []) : {
          device                                = device.name
          interface_id                          = "po${int.id}.${sub.id}"
          ip_dhcp_relay_addresses               = try(sub.ip.dhcp_relay_addresses, [])
          ip_dhcp_relay_information_trusted     = try(sub.ip.dhcp_relay_information_trusted, null)
          ip_dhcp_relay_smart_relay             = try(sub.ip.dhcp_relay_smart_relay, null)
          ip_dhcp_relay_subnet_broadcast        = try(sub.ip.dhcp_relay_subnet_broadcast, null)
          ip_dhcp_relay_information_option      = try(sub.ip.dhcp_relay_information_option, null)
          ip_dhcp_relay_source_subnet           = try(sub.ip.dhcp_relay_source_subnet, null)
          ip_dhcp_relay_source_interface_type   = try(sub.ip.dhcp_relay_source_interface_type, null)
          ip_dhcp_relay_source_interface_id     = try(sub.ip.dhcp_relay_source_interface_id, null)
          ipv6_dhcp_smart_relay                 = try(sub.ipv6.dhcp_smart_relay, null)
          ipv6_dhcp_relay_source_interface_type = try(sub.ipv6.dhcp_relay_source_interface_type, null)
          ipv6_dhcp_relay_source_interface_id   = try(sub.ipv6.dhcp_relay_source_interface_id, null)
          ipv6_dhcp_relay_addresses             = try(sub.ipv6.dhcp_relay_addresses, [])
        } if try(sub.ip.dhcp_relay_addresses, null) != null || try(sub.ip.dhcp_relay_information_trusted, null) != null || try(sub.ip.dhcp_relay_smart_relay, null) != null || try(sub.ip.dhcp_relay_subnet_broadcast, null) != null || try(sub.ip.dhcp_relay_information_option, null) != null || try(sub.ip.dhcp_relay_source_subnet, null) != null || try(sub.ip.dhcp_relay_source_interface_type, null) != null || try(sub.ipv6.dhcp_smart_relay, null) != null || try(sub.ipv6.dhcp_relay_source_interface_type, null) != null || try(sub.ipv6.dhcp_relay_addresses, null) != null]
      ]),
    )
  ])
  dhcp_devices = { for device in local.devices : device.name => device.name
    if try(local.device_config[device.name].dhcp, null) != null ||
    try(local.device_config[device.name].arp.inspection, null) != null ||
    length(local.dhcp_relay_interfaces_map[device.name]) > 0 ||
    length(local.dhcp_snooping_interfaces_map[device.name]) > 0 ||
    length(local.dhcp_dai_interfaces_map[device.name]) > 0 ||
  length(local.dhcp_ip_source_guard_interfaces_map[device.name]) > 0 }
}

resource "nxos_dhcp" "dhcp" {
  for_each                                    = local.dhcp_devices
  device                                      = each.key
  admin_state                                 = null
  relay_information_option                    = try(local.device_config[each.key].dhcp.ip_dhcp_relay.information_option, null)
  relay_information_option_trust              = try(local.device_config[each.key].dhcp.ip_dhcp_relay.information_option_trust, null)
  relay_information_option_vpn                = try(local.device_config[each.key].dhcp.ip_dhcp_relay.information_option_vpn, null)
  relay_information_trust_all                 = try(local.device_config[each.key].dhcp.ip_dhcp_relay.information_trust_all, null)
  relay_information_option_server_id_override = try(local.device_config[each.key].dhcp.ip_dhcp_relay.information_option_server_id_override, null) == null ? null : (try(local.device_config[each.key].dhcp.ip_dhcp_relay.information_option_server_id_override) ? 1 : 0)
  relay_sub_option_circuit_id_customized      = try(local.device_config[each.key].dhcp.ip_dhcp_relay.sub_option_circuit_id_customized, null)
  relay_sub_option_circuit_id_format_string   = try(local.device_config[each.key].dhcp.ip_dhcp_relay.sub_option_circuit_id_format_string, null)
  relay_sub_option_type_cisco                 = try(local.device_config[each.key].dhcp.ip_dhcp_relay.sub_option_type_cisco, null)
  relay_sub_option_format_non_tlv             = try(local.device_config[each.key].dhcp.ip_dhcp_relay.sub_option_format_non_tlv, null)
  smart_relay_global                          = try(local.device_config[each.key].dhcp.ip_dhcp_smart_relay_global, null)
  v4_relay                                    = try(local.device_config[each.key].dhcp.ip_dhcp_relay.enabled, null)
  v6_relay                                    = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.enabled, null)
  relay_v4_over_v6                            = try(local.device_config[each.key].dhcp.ip_dhcp_relay.v4_over_v6, null)
  relay_v6_iapd_route_add                     = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.iapd_route_add, null)
  ipv6_relay_information_option_vpn           = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.information_option_vpn, null)
  ipv6_relay_option_type_cisco                = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.option_type_cisco, null)
  ipv6_relay_option79                         = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.option79, null)
  v6_smart_relay_global                       = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.smart_relay_global, null)
  source_interface                            = try(local.device_config[each.key].dhcp.ip_dhcp_relay.source_interface_type, null) != null ? "${local.intf_prefix_map[try(local.device_config[each.key].dhcp.ip_dhcp_relay.source_interface_type)]}${try(local.device_config[each.key].dhcp.ip_dhcp_relay.source_interface_id, "")}" : null
  ipv6_source_interface_admin_state           = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.source_interface_type, null) != null ? "enabled" : null
  ipv6_source_interface                       = try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.source_interface_type, null) != null ? "${local.intf_prefix_map[try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.source_interface_type)]}${try(local.device_config[each.key].dhcp.ipv6_dhcp_relay.source_interface_id, "")}" : null
  packet_strict_validation                    = try(local.device_config[each.key].dhcp.ip_dhcp_packet_strict_validation, null)
  snooping                                    = try(local.device_config[each.key].dhcp.ip_dhcp_snooping.enabled, null)
  snooping_information_option                 = try(local.device_config[each.key].dhcp.ip_dhcp_snooping.information_option, null)
  snooping_verify_mac_address                 = try(local.device_config[each.key].dhcp.ip_dhcp_snooping.verify_mac_address, null)
  snooping_sub_option_format_non_tlv          = try(local.device_config[each.key].dhcp.ip_dhcp_snooping.sub_option_format_non_tlv, null)
  snoop_sub_option_circuit_id_format_string   = try(local.device_config[each.key].dhcp.ip_dhcp_snooping.sub_option_circuit_id_format_string, null)
  dai_log_buffer_entries                      = try(local.device_config[each.key].arp.inspection.log_buffer_entries, null)
  dai_validate_destination                    = try(local.device_config[each.key].arp.inspection.validate_dst_mac, null)
  dai_validate_ip                             = try(local.device_config[each.key].arp.inspection.validate_ip, null)
  dai_validate_source                         = try(local.device_config[each.key].arp.inspection.validate_src_mac, null)
  relay_interfaces                            = length(local.dhcp_relay_interfaces_map[each.key]) > 0 ? local.dhcp_relay_interfaces_map[each.key] : null
  snooping_vlans = length(try(local.device_config[each.key].dhcp.ip_dhcp_snooping.vlans, [])) > 0 ? merge([for group in try(local.device_config[each.key].dhcp.ip_dhcp_snooping.vlans, []) : {
    for vlan_id in try(provider::utils::normalize_vlans(group.vlans, "list"), []) :
    tostring(vlan_id) => {
      evpn = try(group.evpn, null)
    }
  }]...) : null
  snooping_interfaces = length(local.dhcp_snooping_interfaces_map[each.key]) > 0 ? local.dhcp_snooping_interfaces_map[each.key] : null
  dai_vlans = length(try(local.device_config[each.key].arp.inspection.vlans, [])) > 0 ? merge([for group in try(local.device_config[each.key].arp.inspection.vlans, []) : {
    for vlan_id in try(provider::utils::normalize_vlans(group.vlans, "list"), []) :
    tostring(vlan_id) => {
      log_type = try(local.dai_log_type_map[group.logging_dhcp_bindings], null)
    }
  }]...) : null
  dai_interfaces             = length(local.dhcp_dai_interfaces_map[each.key]) > 0 ? local.dhcp_dai_interfaces_map[each.key] : null
  ip_source_guard_interfaces = length(local.dhcp_ip_source_guard_interfaces_map[each.key]) > 0 ? local.dhcp_ip_source_guard_interfaces_map[each.key] : null
  ip_source_guard_excluded_vlans = length(try(provider::utils::normalize_vlans(local.device_config[each.key].dhcp.ip_dhcp_snooping.ipsg_excluded_vlans, "list"), [])) > 0 ? {
    for vlan_id in provider::utils::normalize_vlans(local.device_config[each.key].dhcp.ip_dhcp_snooping.ipsg_excluded_vlans, "list") : tostring(vlan_id) => {}
  } : null
  ip_source_bindings = length(try(local.device_config[each.key].dhcp.ip_source_bindings, [])) > 0 ? { for binding in try(local.device_config[each.key].dhcp.ip_source_bindings, []) :
    "${binding.ip};${binding.vlan};${upper(join(":", regexall("[0-9A-Fa-f]{2}", replace(binding.mac, "/[^0-9A-Fa-f]/", ""))))};${local.intf_prefix_map[binding.interface_type]}${binding.interface_id}" => {}
  } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_loopback_interface.loopback_interface,
    nxos_physical_interface.physical_interface,
    nxos_port_channel_interface.port_channel_interface,
    nxos_subinterface.subinterface,
    nxos_svi_interface.svi_interface,
    nxos_vrf.vrf,
  ]
}
