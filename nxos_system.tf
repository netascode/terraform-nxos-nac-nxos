locals {
  copp_match_type_map = {
    "match-any" = "MatchAny"
    "match-all" = "MatchAll"
  }

  log_event_map = {
    "link-status-default"  = "linkStatusDefault"
    "link-status-enable"   = "linkStatusEnable"
    "none"                 = "none"
    "trunk-status-default" = "trunkStatusDefault"
    "trunk-status-enable"  = "trunkStatusEnable"
  }
  layer_map = {
    "layer2" = "Layer2"
    "layer3" = "Layer3"
  }
  smart_licensing_transport_map = {
    "callhome" = "transportCallhome"
    "cslu"     = "transportCslu"
    "off"      = "transportOff"
    "smart"    = "transportSmart"
  }
  cdp_format_device_id_map = {
    "none"          = "none"
    "mac"           = "mac"
    "serial-number" = "serialNum"
    "system-name"   = "sysName"
  }
  errdisable_cause_event_map = {
    "bpduguard"          = "event-bpduguard"
    "dcbx_no_ack"        = "event-dcbx-no-ack"
    "failed_port_state"  = "event-set-port-state-failed"
    "link_flap"          = "event-link-flap"
    "loopback"           = "event-loopback"
    "pause_rate_limit"   = "event-pause-rate-limit"
    "psecure_violation"  = "event-psec-violation"
    "security_violation" = "event-sec-violation"
    "storm_control"      = "event-storm-ctrl"
    "udld"               = "event-udld"
    "vpc_peerlink"       = "event-stp-inconsist-vpc-peerlink"
  }
  errdisable_events_by_device = { for device in local.devices : device.name => {
    for cause, event in local.errdisable_cause_event_map : event => {
      detect  = try(local.device_config[device.name].system.errdisable.detect_cause[cause], null)
      recover = try(local.device_config[device.name].system.errdisable.recovery_cause[cause], null)
    } if try(local.device_config[device.name].system.errdisable.detect_cause[cause], null) != null || try(local.device_config[device.name].system.errdisable.recovery_cause[cause], null) != null
  } }
  nd_interfaces = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.vlans, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "vlan${int.id}"
        nd           = try(int.nd, {})
      } if try(int.nd, null) != null],
      [for int in try(local.device_config[device.name].interfaces.loopbacks, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "lo${int.id}"
        nd           = try(int.nd, {})
      } if try(int.nd, null) != null],
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "eth${int.id}"
        nd           = try(int.nd, {})
      } if try(int.nd, null) != null],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "po${int.id}"
        nd           = try(int.nd, {})
      } if try(int.nd, null) != null],
      # Subinterfaces (ethernets)
      flatten([for eth in try(local.device_config[device.name].interfaces.ethernets, []) :
        [for sub in try(eth.subinterfaces, []) : {
          device       = device.name
          vrf          = try(sub.vrf, "default")
          interface_id = "eth${eth.id}.${sub.id}"
          nd           = try(sub.nd, {})
        } if try(sub.nd, null) != null]
      ]),
      # Subinterfaces (port channels)
      flatten([for pc in try(local.device_config[device.name].interfaces.port_channels, []) :
        [for sub in try(pc.subinterfaces, []) : {
          device       = device.name
          vrf          = try(sub.vrf, "default")
          interface_id = "po${pc.id}.${sub.id}"
          nd           = try(sub.nd, {})
        } if try(sub.nd, null) != null]
      ]),
    )
  ])

  cdp_interfaces = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device       = device.name
        interface_id = "eth${int.id}"
        cdp          = try(int.cdp, null)
      } if try(int.cdp, null) != null],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device       = device.name
        interface_id = "po${int.id}"
        cdp          = try(int.cdp, null)
      } if try(int.cdp, null) != null],
      [for int in try(local.device_config[device.name].interfaces.management, []) : {
        device       = device.name
        interface_id = "mgmt${int.id}"
        cdp          = try(int.cdp, null)
      } if try(int.cdp, null) != null],
    )
  ])

  cdp_interfaces_by_device = { for entry in local.cdp_interfaces : entry.device => entry... }

  lldp_interfaces = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device                               = device.name
        interface_id                         = "eth${int.id}"
        lldp_receive                         = try(int.lldp_receive, null)
        lldp_transmit                        = try(int.lldp_transmit, null)
        lldp_tlv_set_management_address      = try(int.lldp_tlv_set_management_address, null)
        lldp_tlv_set_management_address_ipv6 = try(int.lldp_tlv_set_management_address_ipv6, null)
        lldp_tlv_set_vlan                    = try(int.lldp_tlv_set_vlan, null)
        lldp_dcbx_version                    = try(int.lldp_dcbx_version, null)
        } if try(int.lldp_receive, null) != null ||
        try(int.lldp_transmit, null) != null ||
        try(int.lldp_tlv_set_management_address, null) != null ||
        try(int.lldp_tlv_set_management_address_ipv6, null) != null ||
        try(int.lldp_tlv_set_vlan, null) != null ||
      try(int.lldp_dcbx_version, null) != null],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device                               = device.name
        interface_id                         = "po${int.id}"
        lldp_receive                         = try(int.lldp_receive, null)
        lldp_transmit                        = try(int.lldp_transmit, null)
        lldp_tlv_set_management_address      = try(int.lldp_tlv_set_management_address, null)
        lldp_tlv_set_management_address_ipv6 = try(int.lldp_tlv_set_management_address_ipv6, null)
        lldp_tlv_set_vlan                    = try(int.lldp_tlv_set_vlan, null)
        lldp_dcbx_version                    = try(int.lldp_dcbx_version, null)
        } if try(int.lldp_receive, null) != null ||
        try(int.lldp_transmit, null) != null ||
        try(int.lldp_tlv_set_management_address, null) != null ||
        try(int.lldp_tlv_set_management_address_ipv6, null) != null ||
        try(int.lldp_tlv_set_vlan, null) != null ||
      try(int.lldp_dcbx_version, null) != null],
      [for int in try(local.device_config[device.name].interfaces.management, []) : {
        device                               = device.name
        interface_id                         = "mgmt${int.id}"
        lldp_receive                         = try(int.lldp_receive, null)
        lldp_transmit                        = try(int.lldp_transmit, null)
        lldp_tlv_set_management_address      = try(int.lldp_tlv_set_management_address, null)
        lldp_tlv_set_management_address_ipv6 = try(int.lldp_tlv_set_management_address_ipv6, null)
        lldp_tlv_set_vlan                    = try(int.lldp_tlv_set_vlan, null)
        lldp_dcbx_version                    = try(int.lldp_dcbx_version, null)
        } if try(int.lldp_receive, null) != null ||
        try(int.lldp_transmit, null) != null ||
        try(int.lldp_tlv_set_management_address, null) != null ||
        try(int.lldp_tlv_set_management_address_ipv6, null) != null ||
        try(int.lldp_tlv_set_vlan, null) != null ||
      try(int.lldp_dcbx_version, null) != null],
    )
  ])

  lldp_interfaces_by_device = { for entry in local.lldp_interfaces : entry.device => entry... }

  udld_interfaces = flatten([
    for device in local.devices : [
      for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device          = device.name
        interface_id    = "eth${int.id}"
        udld            = try(int.udld, null)
        udld_aggressive = try(int.udld_aggressive, null)
      } if try(int.udld, null) != null ||
      try(int.udld_aggressive, null) != null
    ]
  ])

  udld_interfaces_by_device = { for entry in local.udld_interfaces : entry.device => entry... }

  lacp_interfaces = flatten([
    for device in local.devices : [
      for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device             = device.name
        interface_id       = "eth${int.id}"
        lacp_port_priority = try(int.lacp_port_priority, null)
        lacp_rate          = try(int.lacp_rate, null)
      } if try(int.lacp_port_priority, null) != null ||
      try(int.lacp_rate, null) != null
    ]
  ])

  lacp_interfaces_by_device = { for entry in local.lacp_interfaces : entry.device => entry... }

  ttag_interfaces = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device       = device.name
        interface_id = "eth${int.id}"
        ttag         = try(int.ttag, null)
        ttag_inner   = try(int.ttag_inner, null)
        ttag_marker  = try(int.ttag_marker, null)
        ttag_strip   = try(int.ttag_strip, null)
        } if try(int.ttag, null) != null ||
        try(int.ttag_inner, null) != null ||
        try(int.ttag_marker, null) != null ||
      try(int.ttag_strip, null) != null],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device       = device.name
        interface_id = "po${int.id}"
        ttag         = try(int.ttag, null)
        ttag_inner   = try(int.ttag_inner, null)
        ttag_marker  = try(int.ttag_marker, null)
        ttag_strip   = try(int.ttag_strip, null)
        } if try(int.ttag, null) != null ||
        try(int.ttag_inner, null) != null ||
        try(int.ttag_marker, null) != null ||
      try(int.ttag_strip, null) != null],
    )
  ])

  ttag_interfaces_by_device = { for entry in local.ttag_interfaces : entry.device => entry... }

  nd_interfaces_by_device = { for entry in local.nd_interfaces : entry.device => entry... }

  nd_vrfs_by_device = { for device_name, entries in local.nd_interfaces_by_device : device_name => {
    for vrf in distinct([for e in entries : e.vrf]) : vrf => {
      interfaces = { for e in entries : e.interface_id => e.nd if e.vrf == vrf }
    }
  } }

  arp_interface_attributes = [
    "arp_timeout",
    "arp_cache_intf_limit",
    "arp_gratuitous_request",
    "arp_gratuitous_update",
    "arp_gratuitous_hsrp_duplicate",
    "arp_outside_subnet",
    "arp_delete_adj_on_mac_delete",
    "arp_refresh_adj_on_mac_delete",
    "arp_unnum_svi_dup_ip_detection",
    "proxy_arp",
    "local_proxy_arp",
    "local_proxy_arp_no_hw_flooding",
    "local_proxy_arp_reachable",
  ]

  arp_interfaces_all = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.vlans, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "vlan${int.id}"
        ip           = try(int.ip, {})
      }],
      [for int in try(local.device_config[device.name].interfaces.loopbacks, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "lo${int.id}"
        ip           = try(int.ip, {})
      }],
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "eth${int.id}"
        ip           = try(int.ip, {})
      }],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device       = device.name
        vrf          = try(int.vrf, "default")
        interface_id = "po${int.id}"
        ip           = try(int.ip, {})
      }],
      [for int in try(local.device_config[device.name].interfaces.management, []) : {
        device       = device.name
        vrf          = try(int.vrf, "management")
        interface_id = "mgmt${int.id}"
        ip           = try(int.ip, {})
      }],
      # Subinterfaces (ethernets)
      flatten([for eth in try(local.device_config[device.name].interfaces.ethernets, []) :
        [for sub in try(eth.subinterfaces, []) : {
          device       = device.name
          vrf          = try(sub.vrf, "default")
          interface_id = "eth${eth.id}.${sub.id}"
          ip           = try(sub.ip, {})
        }]
      ]),
      # Subinterfaces (port channels)
      flatten([for pc in try(local.device_config[device.name].interfaces.port_channels, []) :
        [for sub in try(pc.subinterfaces, []) : {
          device       = device.name
          vrf          = try(sub.vrf, "default")
          interface_id = "po${pc.id}.${sub.id}"
          ip           = try(sub.ip, {})
        }]
      ]),
    )
  ])

  arp_interfaces = [for e in local.arp_interfaces_all : e
  if length([for attr in local.arp_interface_attributes : attr if try(e.ip[attr], null) != null]) > 0]

  arp_interfaces_by_device = { for entry in local.arp_interfaces : entry.device => entry... }

  arp_vrfs_by_device = { for device_name, entries in local.arp_interfaces_by_device : device_name => {
    for vrf in distinct([for e in entries : e.vrf]) : vrf => {
      interfaces = { for e in entries : e.interface_id => e.ip if e.vrf == vrf }
    }
  } }

  hypershield_source_interface_type_map = {
    "ethernet"     = "eth"
    "loopback"     = "lo"
    "mgmt"         = "mgmt"
    "port-channel" = "po"
    "vlan"         = "vlan"
    "vni"          = "vni"
  }

  nd_control_values = {
    "redirects"       = "redirects"
    "managed_cfg"     = "managed-cfg"
    "other_cfg"       = "other-cfg"
    "suppress_ra"     = "suppress-ra"
    "suppress_ra_mtu" = "suppress-ra-mtu"
  }

  pvlan_vlans = { for device in local.devices : device.name => [
    for vlan in try(local.device_config[device.name].vlan.vlans, []) : true
    if try(vlan.private_vlan_type, null) != null
  ] }

  pvlan_interfaces = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device                          = device.name
        interface_id                    = "eth${int.id}"
        mapping_primary_vlan            = try(int.switchport.private_vlan.mapping_primary_vlan, null)
        mapping_secondary_vlans         = try(provider::utils::normalize_vlans(try(int.switchport.private_vlan.mapping_secondary_vlans), "string-nxos"), null)
        host_association_primary_vlan   = try(int.switchport.private_vlan.host_association_primary_vlan, null)
        host_association_secondary_vlan = try(int.switchport.private_vlan.host_association_secondary_vlan, null)
        trunk_native_vlan               = try(int.switchport.private_vlan.trunk_native_vlan, null)
        trunk_allowed_vlans             = try(provider::utils::normalize_vlans(try(int.switchport.private_vlan.trunk_allowed_vlans), "string-nxos"), null)
        trunk_promiscuous_mappings      = try(int.switchport.private_vlan.trunk_promiscuous_mappings, [])
        trunk_secondary_associations    = try(int.switchport.private_vlan.trunk_secondary_associations, [])
      } if try(int.switchport.private_vlan, null) != null],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device                          = device.name
        interface_id                    = "po${int.id}"
        mapping_primary_vlan            = try(int.switchport.private_vlan.mapping_primary_vlan, null)
        mapping_secondary_vlans         = try(provider::utils::normalize_vlans(try(int.switchport.private_vlan.mapping_secondary_vlans), "string-nxos"), null)
        host_association_primary_vlan   = try(int.switchport.private_vlan.host_association_primary_vlan, null)
        host_association_secondary_vlan = try(int.switchport.private_vlan.host_association_secondary_vlan, null)
        trunk_native_vlan               = try(int.switchport.private_vlan.trunk_native_vlan, null)
        trunk_allowed_vlans             = try(provider::utils::normalize_vlans(try(int.switchport.private_vlan.trunk_allowed_vlans), "string-nxos"), null)
        trunk_promiscuous_mappings      = try(int.switchport.private_vlan.trunk_promiscuous_mappings, [])
        trunk_secondary_associations    = try(int.switchport.private_vlan.trunk_secondary_associations, [])
      } if try(int.switchport.private_vlan, null) != null],
    )
  ])

  pvlan_interfaces_by_device = { for entry in local.pvlan_interfaces : entry.device => entry... }

  pvlan_svis = flatten([
    for device in local.devices : [
      for int in try(local.device_config[device.name].interfaces.vlans, []) : {
        device          = device.name
        interface_id    = "vlan${int.id}"
        secondary_vlans = try(provider::utils::normalize_vlans(try(int.private_vlan_mapping), "string-nxos"), null)
      } if try(int.private_vlan_mapping, null) != null
    ]
  ])

  pvlan_svis_by_device = { for entry in local.pvlan_svis : entry.device => entry... }

  ngmvpn_vrfs_by_device = { for device in local.devices : device.name => [
    for vrf in try(local.device_config[device.name].vrfs, []) : vrf
    if try(vrf.mdt_v4_vxlan, null) != null || try(vrf.mdt_v6_vxlan, null) != null
  ] }

  mrib_multipath_mode_map = {
    "none"                    = "none"
    "legacy"                  = "legacy"
    "s-g-hash"                = "s-g-hash"
    "s-g-hash-next-hop-based" = "s-g-hash-next-hop"
    "nbm"                     = "nbm"
    "sg-routerid"             = "sg-routerid"
  }

  ngmvpn_configured = { for device in local.devices : device.name =>
    try(local.device_config[device.name].system.ip_multicast_overlay_distributed_dr, null) != null ||
    try(local.device_config[device.name].system.ip_multicast_overlay_spt_only, null) != null ||
    length(try(local.ngmvpn_vrfs_by_device[device.name], [])) > 0
  }

  mpls_interfaces = flatten([
    for device in local.devices : [
      for intf_type, intf_prefix in { "ethernets" = "eth", "port_channels" = "po", "vlans" = "vlan" } : [
        for int in try(local.device_config[device.name].interfaces[intf_type], []) : {
          device       = device.name
          interface_id = "${intf_prefix}${int.id}"
        } if try(int.mpls_ip_forwarding, false)
      ]
    ]
  ])

  mpls_interfaces_by_device = { for entry in local.mpls_interfaces : entry.device => entry... }
  system_devices = { for device in local.devices : device.name => device.name
    if try(local.device_config[device.name].system.hostname, null) != null ||
    try(local.device_config[device.name].system.mtu, null) != null ||
    try(local.device_config[device.name].system.ethernet, null) != null ||
    try(local.device_config[device.name].system.errdisable, null) != null ||
    try(local.device_config[device.name].system.mac_address_table, null) != null ||
    try(local.device_config[device.name].system.boot, null) != null ||
    try(local.device_config[device.name].system.cfs_distribute, null) != null ||
    try(local.device_config[device.name].system.cfs_eth_distribute, null) != null ||
    try(local.device_config[device.name].system.cfs_ipv4_distribute, null) != null ||
    try(local.device_config[device.name].system.cfs_ipv4_mcast_address, null) != null ||
    try(local.device_config[device.name].system.cfs_ipv6_distribute, null) != null ||
    try(local.device_config[device.name].system.cfs_ipv6_mcast_address, null) != null ||
    length(try(local.device_config[device.name].system.interface_breakout_modules, [])) > 0 ||
    length(try(local.device_config[device.name].system.cli_aliases, [])) > 0 ||
    try(local.device_config[device.name].system.copp_profile, null) != null ||
    try(local.device_config[device.name].system.copp_rate_limit, null) != null ||
    try(local.device_config[device.name].system.control_plane_service_policy_input, null) != null ||
    length(try(local.device_config[device.name].qos.control_plane_class_maps, [])) > 0 ||
    length(try(local.device_config[device.name].qos.control_plane_policy_maps, [])) > 0 ||
    try(local.device_config[device.name].system.hardware_qos.dynamic_buffer_sharing, null) != null ||
    try(local.device_config[device.name].system.default_reset_dei, null) != null ||
    try(local.device_config[device.name].qos.statistics, null) != null ||
    try(local.device_config[device.name].qos.qos_policies_statistics, null) != null ||
    try(local.device_config[device.name].system.clock, null) != null ||
    try(local.device_config[device.name].system.icam_monitor_interval, null) != null ||
    try(local.device_config[device.name].system.icam_monitor_history, null) != null ||
    try(local.device_config[device.name].system.icam_monitor_scale, null) != null ||
    try(local.device_config[device.name].system.smart_licensing_transport, null) != null ||
    try(local.device_config[device.name].system.smart_licensing_url_cslu, null) != null ||
    try(local.device_config[device.name].system.line_console_exec_timeout, null) != null ||
    try(local.device_config[device.name].system.line_vty_exec_timeout, null) != null ||
    try(local.device_config[device.name].system.line_vty_session_limit, null) != null ||
    length(try(local.device_config[device.name].system.vdcs, [])) > 0 ||
    try(local.device_config[device.name].arp, null) != null ||
    try(local.device_config[device.name].nd, null) != null ||
    try(local.device_config[device.name].cdp, null) != null ||
    try(local.device_config[device.name].dns, null) != null ||
    try(local.device_config[device.name].lldp, null) != null ||
    try(local.device_config[device.name].udld, null) != null ||
    try(local.device_config[device.name].lacp, null) != null ||
    try(local.device_config[device.name].vpc.ip_arp_synchronize, null) != null ||
    try(local.device_config[device.name].vpc.ipv6_nd_synchronize, null) != null ||
    try(local.device_config[device.name].system.nxapi, null) != null ||
    try(local.device_config[device.name].system.hypershield, null) != null ||
    try(local.device_config[device.name].system.ssh, null) != null ||
    try(local.device_config[device.name].system.grpc, null) != null ||
    length(try(local.nd_interfaces_by_device[device.name], [])) > 0 ||
    length(try(local.arp_interfaces_by_device[device.name], [])) > 0 ||
    length(try(local.cdp_interfaces_by_device[device.name], [])) > 0 ||
    length(try(local.lldp_interfaces_by_device[device.name], [])) > 0 ||
    length(try(local.udld_interfaces_by_device[device.name], [])) > 0 ||
    length(try(local.lacp_interfaces_by_device[device.name], [])) > 0 ||
    try(local.device_config[device.name].system.erspan_origin_ip_address, null) != null ||
    try(local.device_config[device.name].system.erspan_origin_ipv6_address, null) != null ||
    try(local.device_config[device.name].system.ttag_marker_interval, null) != null ||
    length(try(local.ttag_interfaces_by_device[device.name], [])) > 0 ||
    try(local.device_config[device.name].system.private_vlan_fex_trunk, null) != null ||
    length(try(local.pvlan_vlans[device.name], [])) > 0 ||
    length(try(local.pvlan_interfaces_by_device[device.name], [])) > 0 ||
    length(try(local.pvlan_svis_by_device[device.name], [])) > 0 ||
    try(local.device_config[device.name].feature.password_encryption_aes, null) != null ||
    try(local.device_config[device.name].feature.password_encryption_aes_tam, null) != null ||
    try(local.device_config[device.name].system.acllog_match_log_level, null) != null ||
    try(local.device_config[device.name].system.logging_ip_access_list, null) != null ||
    try(local.device_config[device.name].system.ip_dscp_lop, null) != null ||
    try(local.device_config[device.name].system.ip_tcp_mss, null) != null ||
    try(local.device_config[device.name].system.ip_tcp_path_mtu_discovery, null) != null ||
    try(local.device_config[device.name].system.ip_tcp_synwait_time, null) != null ||
    try(local.device_config[device.name].system.sockets_local_port_range_start_port, null) != null ||
    try(local.device_config[device.name].system.sockets_local_port_range_end_port, null) != null ||
    length(try(local.device_config[device.name].system.ip_ssh_source_interfaces, [])) > 0 ||
    length(try(local.device_config[device.name].system.ip_ftp_source_interfaces, [])) > 0 ||
    try(local.ngmvpn_configured[device.name], false) ||
    try(local.device_config[device.name].system.ip_multicast_multipath, null) != null ||
    try(local.device_config[device.name].system.ip_multicast_multipath_resilient, null) != null ||
    try(local.device_config[device.name].system.ip_multicast_rpf_prefer_nbr, null) != null ||
    try(local.device_config[device.name].system.ip_routing_multicast_holddown, null) != null ||
    try(local.device_config[device.name].system.ip_routing_multicast_mfdm_buffer_route_count, null) != null ||
    try(local.device_config[device.name].system.l2rib, null) != null ||
    try(local.device_config[device.name].system.ngoam, null) != null ||
  length(try(local.mpls_interfaces_by_device[device.name], [])) > 0 }
}

resource "nxos_system" "system" {
  for_each = local.system_devices
  device   = each.key

  # topSystem attributes
  name = try(local.device_config[each.key].system.hostname, null)

  # ethpmInst attributes (ethernet)
  ethernet_mtu                                  = try(local.device_config[each.key].system.mtu, null)
  ethernet_default_admin_state                  = try(local.device_config[each.key].system.ethernet.default_switchport_shutdown, null) != null ? (try(local.device_config[each.key].system.ethernet.default_switchport_shutdown) ? "down" : "up") : null
  ethernet_admin_link_down_syslog_level         = try(local.device_config[each.key].system.ethernet.admin_link_down_syslog_level, null)
  ethernet_admin_link_up_syslog_level           = try(local.device_config[each.key].system.ethernet.admin_link_up_syslog_level, null)
  ethernet_allow_unsupported_sfp                = try(local.device_config[each.key].system.ethernet.service_unsupported_transceiver, null)
  ethernet_interface_syslog_info                = try(local.device_config[each.key].system.ethernet.interface_syslog_info, null)
  ethernet_log_event                            = try(local.device_config[each.key].system.ethernet.logging_event_port, null) != null ? try(local.log_event_map[try(local.device_config[each.key].system.ethernet.logging_event_port)], null) : null
  ethernet_default_layer                        = try(local.layer_map[try(local.device_config[each.key].system.ethernet.default_switchport)], null)
  ethernet_system_interface_admin_state         = try(local.device_config[each.key].system.ethernet.default_interface_shutdown, null)
  ethernet_system_link_failure_laser_on         = try(local.device_config[each.key].system.ethernet.link_failure_laser_on, null)
  ethernet_system_storm_control_multi_threshold = try(local.device_config[each.key].system.ethernet.storm_control_multicast, null)
  ethernet_vlan_tag_native                      = try(local.device_config[each.key].system.ethernet.dot1q_tag_native, null)

  # ethpmErrDisRecover / ethpmEvent attributes (errdisable)
  errdisable_recovery_interval = try(local.device_config[each.key].system.errdisable.recovery_interval, null)
  errdisable_events            = length(try(local.errdisable_events_by_device[each.key], {})) > 0 ? local.errdisable_events_by_device[each.key] : null

  # l2Macs / l2StaticEntry attributes (mac address-table)
  mac_address_table_aging_time            = try(local.device_config[each.key].system.mac_address_table.aging_time, null)
  mac_address_table_system_limit          = try(local.device_config[each.key].system.mac_address_table.limit_system, null)
  mac_address_table_user_defined_limit    = try(local.device_config[each.key].system.mac_address_table.limit_user_defined, null)
  mac_address_table_notification_mac_move = try(local.device_config[each.key].system.mac_address_table.notification_mac_move, null)
  mac_address_table_threshold_limit       = try(local.device_config[each.key].system.mac_address_table.notification_threshold_limit, null)
  mac_address_table_threshold_interval    = try(local.device_config[each.key].system.mac_address_table.notification_threshold_interval, null)
  mac_address_table_static_clear          = try(local.device_config[each.key].system.mac_address_table.static_clear, null)
  mac_address_table_static_entries = length(try(local.device_config[each.key].system.mac_address_table.statics, [])) > 0 ? { for st in try(local.device_config[each.key].system.mac_address_table.statics, []) : "vlan-${st.vlan};${upper(join(":", regexall("[0-9A-Fa-f]{2}", replace(st.mac, "/[^0-9A-Fa-f]/", ""))))}" => {
    interface_id = try(st.interface_type, null) != null ? "${local.intf_prefix_map[try(st.interface_type)]}${try(st.interface_id, "")}" : null
    drop         = try(st.drop, null)
  } } : null

  # arpEntity / arpInst attributes
  arp_admin_state                         = null
  arp_instance_admin_state                = null
  arp_allow_static_arp_outside_subnet     = try(local.device_config[each.key].arp.allow_static_arp_outside_subnet, null) != null ? (try(local.device_config[each.key].arp.allow_static_arp_outside_subnet) ? "enabled" : "disabled") : null
  arp_unnumbered_svi_software_replication = try(local.device_config[each.key].arp.unnum_svi_sw_replication, null) != null ? (try(local.device_config[each.key].arp.unnum_svi_sw_replication) ? "enabled" : "disabled") : null
  arp_cache_limit                         = try(local.device_config[each.key].arp.cache_limit, null)
  arp_cache_syslog_rate                   = try(local.device_config[each.key].arp.cache_syslog_rate, null)
  arp_evpn_timeout                        = try(local.device_config[each.key].arp.evpn_timeout, null)
  arp_interface_cache_limit               = try(local.device_config[each.key].arp.cache_intf_limit, null)
  arp_ip_adjacency_route_distance         = try(local.device_config[each.key].arp.adjacency_route_distance, null)
  arp_ip_arp_cos                          = try(local.device_config[each.key].arp.cos, null)
  arp_off_list_timeout                    = try(local.device_config[each.key].arp.off_list_timeout, null)
  arp_rarp_fabric_forwarding              = try(local.device_config[each.key].arp.rarp_fabric_forwarding, null) != null ? (try(local.device_config[each.key].arp.rarp_fabric_forwarding) ? "enabled" : "disabled") : null
  arp_rarp_fabric_forwarding_rate         = try(local.device_config[each.key].arp.rarp_fabric_forwarding_rate_limit, null)
  arp_resolve_outside_subnet              = try(local.device_config[each.key].arp.outside_subnet, null) != null ? (try(local.device_config[each.key].arp.outside_subnet) ? "enabled" : "disabled") : null
  arp_suppression_timeout                 = try(local.device_config[each.key].arp.suppression_timeout, null)
  arp_timeout                             = try(local.device_config[each.key].arp.timeout, null)

  # arpDom -> arpIf nested maps (VRF -> interfaces)
  arp_vrfs = length(try(local.arp_vrfs_by_device[each.key], {})) > 0 ? { for vrf_name, vrf_data in try(local.arp_vrfs_by_device[each.key], {}) : vrf_name => {
    interfaces = { for int_id, ip in vrf_data.interfaces : int_id => {
      delete_adjacency_on_mac_delete            = try(ip.arp_delete_adj_on_mac_delete, null) != null ? (ip.arp_delete_adj_on_mac_delete ? "enabled" : "disabled") : null
      duplicate_ip_detection_for_unnumbered_svi = try(ip.arp_unnum_svi_dup_ip_detection, null) != null ? (ip.arp_unnum_svi_dup_ip_detection ? "enabled" : "disabled") : null
      gratuitous_hsrp_duplicate                 = try(ip.arp_gratuitous_hsrp_duplicate, null) != null ? (ip.arp_gratuitous_hsrp_duplicate ? "enabled" : "disabled") : null
      gratuitous_request                        = try(ip.arp_gratuitous_request, null) != null ? (ip.arp_gratuitous_request ? "enabled" : "disabled") : null
      gratuitous_update                         = try(ip.arp_gratuitous_update, null) != null ? (ip.arp_gratuitous_update ? "enabled" : "disabled") : null
      interface_cache_limit                     = try(ip.arp_cache_intf_limit, null)
      # `ip local-proxy-arp no-hw-flooding|reachable` implies `ip local-proxy-arp`
      local_proxy_arp                      = try(ip.local_proxy_arp_no_hw_flooding, false) || try(ip.local_proxy_arp_reachable, false) ? "enabled" : (try(ip.local_proxy_arp, null) != null ? (ip.local_proxy_arp ? "enabled" : "disabled") : null)
      local_proxy_arp_no_hardware_flooding = try(ip.local_proxy_arp_no_hw_flooding, null) != null ? (ip.local_proxy_arp_no_hw_flooding ? "enabled" : "disabled") : null
      local_proxy_arp_reachable            = try(ip.local_proxy_arp_reachable, null) != null ? (ip.local_proxy_arp_reachable ? "enabled" : "disabled") : null
      proxy_arp                            = try(ip.proxy_arp, null) != null ? (ip.proxy_arp ? "enabled" : "disabled") : null
      refresh_timer_for_mac_delete         = try(ip.arp_refresh_adj_on_mac_delete, null)
      resolve_outside_subnet               = try(ip.arp_outside_subnet, null) != null ? (ip.arp_outside_subnet ? "enabled" : "disabled") : null
      timeout                              = try(ip.arp_timeout, null)
    } }
  } } : null

  # arpVpcDom nested map
  arp_vpc_domains = try(local.device_config[each.key].vpc.ip_arp_synchronize, null) != null ? { tostring(try(local.device_config[each.key].vpc.domain_id)) = {
    arp_sync = try(local.device_config[each.key].vpc.ip_arp_synchronize, null) == null ? null : (try(local.device_config[each.key].vpc.ip_arp_synchronize) ? "enabled" : "disabled")
  } } : null

  # ndEntity / ndInst attributes
  nd_admin_state                         = null
  nd_instance_admin_state                = null
  nd_accept_solicit_neighbor_entry       = try(local.device_config[each.key].nd.solicit_na, null)
  nd_aging_interval                      = try(local.device_config[each.key].nd.aging_interval, null)
  nd_cache_limit                         = try(local.device_config[each.key].nd.cache_limit, null)
  nd_cache_syslog_rate                   = try(local.device_config[each.key].nd.cache_syslog_rate, null)
  nd_ipv6_adjacency_route_distance       = try(local.device_config[each.key].nd.adjacency_route_distance, null)
  nd_off_list_timeout                    = try(local.device_config[each.key].nd.off_list_timeout, null)
  nd_probe_interval_for_solicit_neighbor = try(local.device_config[each.key].nd.solicit_na_interval, null)
  nd_solicit_neighbor_advertisement      = try(local.device_config[each.key].nd.solicit_neighbor_advertisement, null) != null ? (try(local.device_config[each.key].nd.solicit_neighbor_advertisement) ? "enabled" : "disabled") : null

  # tcpudpEntity / tcpudpInst attributes
  tcp_dscp_locally_originated_packets = try(local.device_config[each.key].system.ip_dscp_lop, null)
  tcp_mss                             = try(local.device_config[each.key].system.ip_tcp_mss, null)
  tcp_path_mtu_discovery              = try(local.device_config[each.key].system.ip_tcp_path_mtu_discovery, null) == null ? null : (try(local.device_config[each.key].system.ip_tcp_path_mtu_discovery) ? "enabled" : "disabled")
  tcp_syn_wait_time                   = try(local.device_config[each.key].system.ip_tcp_synwait_time, null)
  tcp_start_port_range                = try(local.device_config[each.key].system.sockets_local_port_range_start_port, null)
  tcp_end_port_range                  = try(local.device_config[each.key].system.sockets_local_port_range_end_port, null)

  # ndVpcDom nested map
  nd_vpc_domains = try(local.device_config[each.key].vpc.ipv6_nd_synchronize, null) != null ? { tostring(try(local.device_config[each.key].vpc.domain_id)) = {
    nd_sync = try(local.device_config[each.key].vpc.ipv6_nd_synchronize, null) == null ? null : (try(local.device_config[each.key].vpc.ipv6_nd_synchronize) ? "enabled" : "disabled")
  } } : null

  # ndDom -> ndIf nested maps (VRF -> interfaces)
  nd_vrfs = length(try(local.nd_vrfs_by_device[each.key], {})) > 0 ? { for vrf_name, vrf_data in try(local.nd_vrfs_by_device[each.key], {}) : vrf_name => {
    interfaces = { for int_id, nd in vrf_data.interfaces : int_id => {
      boot_file_url                  = try(nd.ra_bootfile_url, null)
      control                        = length(compact([for flag, value in local.nd_control_values : value if try({ "redirects" = nd.redirects, "managed_cfg" = nd.managed_config_flag, "other_cfg" = nd.other_config_flag, "suppress_ra" = nd.suppress_ra, "suppress_ra_mtu" = nd.suppress_ra_mtu }[flag], false)])) > 0 ? join(",", compact([for flag, value in local.nd_control_values : value if try({ "redirects" = nd.redirects, "managed_cfg" = nd.managed_config_flag, "other_cfg" = nd.other_config_flag, "suppress_ra" = nd.suppress_ra, "suppress_ra_mtu" = nd.suppress_ra_mtu }[flag], false)])) : null
      dad_attempts                   = try(nd.dad_attempts, null)
      dadns_interval                 = try(nd.dadns_interval, null)
      default_ra_lifetime            = try(nd.default_ra_lifetime, null) != null ? (nd.default_ra_lifetime ? "enabled" : "disabled") : null
      delete_adjacency_on_mac_delete = try(nd.delete_adj_on_mac_delete, null) != null ? (nd.delete_adj_on_mac_delete ? "enabled" : "disabled") : null
      dns_search_list_suppress       = try(nd.ra_dns_search_list_suppress, null) != null ? (nd.ra_dns_search_list_suppress ? "enabled" : "disabled") : null
      dns_suppress                   = try(nd.ra_dns_server_suppress, null) != null ? (nd.ra_dns_server_suppress ? "enabled" : "disabled") : null
      hop_limit                      = try(nd.hop_limit, null)
      mac_extract                    = try(nd.mac_extract, null)
      mtu                            = try(nd.mtu, null)
      neighbor_solicit_interval      = try(nd.ns_interval, null)
      ra_interval                    = try(nd.ra_interval, null)
      ra_interval_min                = try(nd.ra_interval_minimum, null)
      ra_lifetime                    = try(nd.ra_lifetime, null)
      reachable_time                 = try(nd.reachable_time, null)
      retransmit_timer               = try(nd.retrans_timer, null)
      route_suppress                 = try(nd.ra_route_suppress, null) != null ? (nd.ra_route_suppress ? "enabled" : "disabled") : null
      router_preference              = try(nd.router_preference, null)
    } }
  } } : null

  # datetimeClock attributes
  clock_format        = try(local.device_config[each.key].system.clock.format, null)
  clock_format_debug  = try(local.device_config[each.key].system.clock.format_show_timezone_debug, null)
  clock_format_syslog = try(local.device_config[each.key].system.clock.format_show_timezone_syslog, null)
  clock_protocol      = try(local.device_config[each.key].system.clock.protocol, null)

  # datetimeTimezone attributes
  clock_timezone_name    = try(local.device_config[each.key].system.clock.timezone_name, null)
  clock_timezone_hours   = try(local.device_config[each.key].system.clock.timezone_hours, null)
  clock_timezone_minutes = try(local.device_config[each.key].system.clock.timezone_minutes, null)

  # datetimeSummerT attributes
  clock_summer_time_name           = try(local.device_config[each.key].system.clock.summer_time.name, null)
  clock_summer_time_offset_minutes = try(local.device_config[each.key].system.clock.summer_time.offset_minutes, null)
  clock_summer_time_start_week     = try(local.device_config[each.key].system.clock.summer_time.start_week, null)
  clock_summer_time_start_day      = try(local.device_config[each.key].system.clock.summer_time.start_day, null)
  clock_summer_time_start_month    = try(local.device_config[each.key].system.clock.summer_time.start_month, null)
  clock_summer_time_start_time     = try(local.device_config[each.key].system.clock.summer_time.start_time, null)
  clock_summer_time_end_week       = try(local.device_config[each.key].system.clock.summer_time.end_week, null)
  clock_summer_time_end_day        = try(local.device_config[each.key].system.clock.summer_time.end_day, null)
  clock_summer_time_end_month      = try(local.device_config[each.key].system.clock.summer_time.end_month, null)
  clock_summer_time_end_time       = try(local.device_config[each.key].system.clock.summer_time.end_time, null)

  # bootBoot / bootImage attributes
  boot_auto_copy             = try(local.device_config[each.key].system.boot.auto_copy, null) == null ? null : (try(local.device_config[each.key].system.boot.auto_copy) ? "enable" : "disable")
  boot_dhcp                  = try(local.device_config[each.key].system.boot.dhcp, null)
  boot_exclude_configuration = try(local.device_config[each.key].system.boot.exclude_configuration, null) == null ? null : (try(local.device_config[each.key].system.boot.exclude_configuration) ? "enable" : "disable")
  boot_mode                  = try(local.device_config[each.key].system.boot.mode, null)
  boot_order                 = try(local.device_config[each.key].system.boot.order, null)
  boot_poap                  = try(local.device_config[each.key].system.boot.poap, null) == null ? null : (try(local.device_config[each.key].system.boot.poap) ? "enable" : "disable")
  boot_aci                   = try(local.device_config[each.key].system.boot.aci, null)
  boot_image_verification    = try(local.device_config[each.key].system.boot.image_verify, null) == null ? null : (try(local.device_config[each.key].system.boot.image_verify) ? "enable" : "disable")
  boot_image_supervisor_1    = try(local.device_config[each.key].system.boot.nxos_sup_1, null)
  boot_image_supervisor_2    = try(local.device_config[each.key].system.boot.nxos_sup_2, null)

  # imBreakout / imMod / imFpP nested maps
  breakout_modules = length(try(local.device_config[each.key].system.interface_breakout_modules, [])) > 0 ? { for mod in try(local.device_config[each.key].system.interface_breakout_modules, []) : mod.id => {
    front_panel_ports = length(try(mod.ports, [])) > 0 ? { for port in try(mod.ports, []) : port.id => {
      breakout_map = try(port.map, null)
    } } : null
  } } : null

  # cfsEntity / cfsInst attributes
  cfs_distribute             = try(local.device_config[each.key].system.cfs_distribute, null) == null ? null : (try(local.device_config[each.key].system.cfs_distribute) ? "enabled" : "disabled")
  cfs_ethernet_distribution  = try(local.device_config[each.key].system.cfs_eth_distribute, null) == null ? null : (try(local.device_config[each.key].system.cfs_eth_distribute) ? "enabled" : "disabled")
  cfs_ipv4_distribution      = try(local.device_config[each.key].system.cfs_ipv4_distribute, null) == null ? null : (try(local.device_config[each.key].system.cfs_ipv4_distribute) ? "enabled" : "disabled")
  cfs_ipv4_multicast_address = try(local.device_config[each.key].system.cfs_ipv4_mcast_address, null)
  cfs_ipv6_distribution      = try(local.device_config[each.key].system.cfs_ipv6_distribute, null) == null ? null : (try(local.device_config[each.key].system.cfs_ipv6_distribute) ? "enabled" : "disabled")
  cfs_ipv6_multicast_address = try(local.device_config[each.key].system.cfs_ipv6_mcast_address, null)

  # coppEntity / coppProfile attributes
  copp_rate_limiter = try(local.device_config[each.key].system.copp_rate_limit, null)
  copp_profile_type = try(local.device_config[each.key].system.copp_profile, null)

  # coppClass nested map
  copp_class_maps = length(try(local.device_config[each.key].qos.control_plane_class_maps, [])) > 0 ? { for cm in try(local.device_config[each.key].qos.control_plane_class_maps, []) : cm.name => {
    match_type            = try(local.copp_match_type_map[try(cm.match_type)], null)
    access_groups         = length(try(cm.match_access_group_names, [])) > 0 ? { for acl in try(cm.match_access_group_names, []) : acl => {} } : null
    exceptions            = length(try(cm.match_exceptions, [])) > 0 ? { for option in try(cm.match_exceptions, []) : option => {} } : null
    exception_ip_option   = try(cm.match_exception_ip_option, null)
    exception_ipv6_option = try(cm.match_exception_ipv6_option, null)
    exception_ip_icmp     = length(try(cm.match_exception_ip_icmp, [])) > 0 ? { for option in try(cm.match_exception_ip_icmp, []) : option => {} } : null
    exception_ipv6_icmp   = length(try(cm.match_exception_ipv6_icmp, [])) > 0 ? { for option in try(cm.match_exception_ipv6_icmp, []) : option => {} } : null
    exception_multicast   = length(try(cm.match_exception_multicast, [])) > 0 ? { for option in try(cm.match_exception_multicast, []) : option => {} } : null
    protocols = anytrue([
      try(cm.match_protocol_arp, false),
      try(cm.match_protocol_mpls, false),
      try(cm.match_protocol_mpls_router_alert, false),
      try(cm.match_protocol_mpls_exp, null) != null,
      ]) ? merge(
      try(cm.match_protocol_arp, false) ? { "arp" = {} } : {},
      try(cm.match_protocol_mpls, false) || (try(cm.match_protocol_mpls_exp, null) != null && try(cm.match_protocol_mpls_exp, null) != 6) ? { "mpls" = {
        mpls_exp = try(cm.match_protocol_mpls_exp, null) != 6 ? try(cm.match_protocol_mpls_exp, null) : null
      } } : {},
      try(cm.match_protocol_mpls_router_alert, false) ? { "mplsralert" = {} } : {},
      try(cm.match_protocol_mpls_exp, null) == 6 ? { "mplsexp6" = {} } : {},
    ) : null
    redirect = try(cm.match_redirect, null)
  } } : null

  # coppPolicy nested map
  copp_policy_maps = length(try(local.device_config[each.key].qos.control_plane_policy_maps, [])) > 0 ? { for pm in try(local.device_config[each.key].qos.control_plane_policy_maps, []) : pm.name => {
    classes = length(try(pm.classes, [])) > 0 ? { for class in try(pm.classes, []) : class.name => {
      insert_before = try(class.insert_before, null)
      police = try(class.police.cir_rate, null) != null && try(class.police.pir_rate, null) == null ? {
        "${class.police.cir_rate};${try(class.police.cir_unit, "pps")};${try(class.police.bc_rate, 16)};${try(class.police.bc_unit, "packets")}" = {
          conform_action = try(class.police.conform_action, null)
          violate_action = try(class.police.violate_action, null)
        }
      } : null
      two_rate_police_cir_rate       = try(class.police.pir_rate, null) != null ? try(class.police.cir_rate, null) : null
      two_rate_police_bc_rate        = try(class.police.pir_rate, null) != null ? try(class.police.bc_rate, null) : null
      two_rate_police_bc_unit        = try(class.police.pir_rate, null) != null ? try(class.police.bc_unit, null) : null
      two_rate_police_pir_rate       = try(class.police.pir_rate, null)
      two_rate_police_be_rate        = try(class.police.pir_rate, null) != null ? try(class.police.be_rate, null) : null
      two_rate_police_be_unit        = try(class.police.pir_rate, null) != null ? try(class.police.be_unit, null) : null
      two_rate_police_conform_action = try(class.police.pir_rate, null) != null ? try(class.police.conform_action, null) : null
      two_rate_police_exceed_action  = try(class.police.pir_rate, null) != null ? try(class.police.exceed_action, null) : null
      two_rate_police_violate_action = try(class.police.pir_rate, null) != null ? try(class.police.violate_action, null) : null
      set_cos = try(class.set_cos, null) != null ? {
        (tostring(class.set_cos)) = {
          inner = try(class.set_cos_inner, null)
        }
      } : null
      set_dscp        = try(class.set_dscp, null)
      set_dscp_tunnel = try(class.set_dscp_tunnel, null)
      logging_drop = try(class.logging_drop_threshold, null) != null ? {
        "${class.logging_drop_threshold};${try(class.logging_drop_level, 1)}" = {}
      } : null
    } } : null
  } } : null

  # coppService nested map
  copp_service_policies = try(local.device_config[each.key].system.control_plane_service_policy_input, null) != null ? {
    (try(local.device_config[each.key].system.control_plane_service_policy_input)) = {}
  } : null

  # ipqosEntity attributes
  qos_dynamic_buffer_sharing = try(local.device_config[each.key].system.hardware_qos.dynamic_buffer_sharing, null)
  qos_policies_statistics    = try(local.device_config[each.key].qos.qos_policies_statistics, null) == null ? null : (try(local.device_config[each.key].qos.qos_policies_statistics) ? "enabled" : "disabled")
  qos_reset_dei              = try(local.device_config[each.key].system.default_reset_dei, null)
  qos_statistics             = try(local.device_config[each.key].qos.statistics, null) == null ? null : (try(local.device_config[each.key].qos.statistics) ? "enabled" : "disabled")

  # vshdCliAlias nested map
  cli_aliases = length(try(local.device_config[each.key].system.cli_aliases, [])) > 0 ? { for alias in try(local.device_config[each.key].system.cli_aliases, []) : alias.name => {
    command = try(alias.command, null)
  } } : null

  # licensemanagerSmartLicensing attributes
  smart_licensing_transport_mode     = try(local.smart_licensing_transport_map[try(local.device_config[each.key].system.smart_licensing_transport)], null)
  smart_licensing_transport_cslu_url = try(local.device_config[each.key].system.smart_licensing_url_cslu, null)

  # terminalTerminal attributes
  console_exec_timeout = try(local.device_config[each.key].system.line_console_exec_timeout, null)
  vty_exec_timeout     = try(local.device_config[each.key].system.line_vty_exec_timeout, null)
  vty_session_limit    = try(local.device_config[each.key].system.line_vty_session_limit, null)

  # icamEntity / icamInst / icamScale attributes
  icam_monitor_interval         = try(local.device_config[each.key].system.icam_monitor_interval, null)
  icam_number_of_intervals      = try(local.device_config[each.key].system.icam_monitor_history, null)
  icam_scale_configuration      = try(local.device_config[each.key].system.icam_monitor_scale, null)
  icam_scale_critical_threshold = try(local.device_config[each.key].system.icam_monitor_scale_threshold_critical, null)
  icam_scale_info_threshold     = try(local.device_config[each.key].system.icam_monitor_scale_threshold_info, null)
  icam_scale_warning_threshold  = try(local.device_config[each.key].system.icam_monitor_scale_threshold_warning, null)

  # nwVdc nested map
  vdcs = length(try(local.device_config[each.key].system.vdcs, [])) > 0 ? { for vdc in try(local.device_config[each.key].system.vdcs, []) : vdc.id => {
    resource_limits = {
      port_channel_maximum = try(vdc.resource_limits.port_channel_maximum, null)
      port_channel_minimum = try(vdc.resource_limits.port_channel_minimum, null)
      vlan_maximum         = try(vdc.resource_limits.vlan_maximum, null)
      vlan_minimum         = try(vdc.resource_limits.vlan_minimum, null)
      vrf_maximum          = try(vdc.resource_limits.vrf_maximum, null)
      vrf_minimum          = try(vdc.resource_limits.vrf_minimum, null)
    }
  } } : null

  # cdpInst attributes
  cdp_transmit_frequency = try(local.device_config[each.key].cdp.timer, null)
  cdp_hold_interval      = try(local.device_config[each.key].cdp.holdtime, null)
  cdp_version            = try(local.device_config[each.key].cdp.advertise, null)
  cdp_device_id_type     = try(local.cdp_format_device_id_map[try(local.device_config[each.key].cdp.format_device_id)], null)
  cdp_pnp_startup_vlan   = try(local.device_config[each.key].cdp.pnp_startup_vlan, null)

  # cdpIf nested map
  cdp_interfaces = length(try(local.cdp_interfaces_by_device[each.key], [])) > 0 ? { for entry in try(local.cdp_interfaces_by_device[each.key], []) : entry.interface_id => {
    admin_state = try(entry.cdp, null) == null ? null : (entry.cdp ? "enabled" : "disabled")
  } } : null

  # dnsEntity attributes
  dns_admin_state = try(local.device_config[each.key].dns.domain_lookup, null) == null ? null : (try(local.device_config[each.key].dns.domain_lookup) ? "enabled" : "disabled")
  dns_profiles = anytrue([
    try(local.device_config[each.key].dns.domain_name, null) != null,
    length(try(local.device_config[each.key].dns.domain_lists, [])) > 0,
    length(try(local.device_config[each.key].dns.name_servers, [])) > 0,
    length(try(local.device_config[each.key].dns.hosts, [])) > 0,
    length(try(local.device_config[each.key].dns.vrfs, [])) > 0,
    ]) ? {
    "default" = {
      domain_name = try(local.device_config[each.key].dns.domain_name, null)
      providers = length(try(local.device_config[each.key].dns.name_servers, [])) > 0 ? { for ns in try(local.device_config[each.key].dns.name_servers, []) : ns.ip => {
        source_interface = try(ns.source_interface_type, null) != null ? "${local.intf_prefix_map[try(ns.source_interface_type)]}${try(ns.source_interface_id, "")}" : null
      } } : null
      domain_lists = length(try(local.device_config[each.key].dns.domain_lists, [])) > 0 ? { for dl in try(local.device_config[each.key].dns.domain_lists, []) : dl => {} } : null
      hosts = length(try(local.device_config[each.key].dns.hosts, [])) > 0 ? { for host in try(local.device_config[each.key].dns.hosts, []) : host.name => {
        ipv4_address = try(host.ip_address, null)
        ipv6_address = try(host.ipv6_address, null)
      } } : null
      vrfs = length(try(local.device_config[each.key].dns.vrfs, [])) > 0 ? { for vrf in try(local.device_config[each.key].dns.vrfs, []) : vrf.vrf => {
        domain_name = try(vrf.domain_name, null)
        providers = length(try(vrf.name_servers, [])) > 0 ? { for ns in try(vrf.name_servers, []) : ns.ip => {
          source_interface = try(ns.source_interface_type, null) != null ? "${local.intf_prefix_map[try(ns.source_interface_type)]}${try(ns.source_interface_id, "")}" : null
        } } : null
        domain_lists = length(try(vrf.domain_lists, [])) > 0 ? { for dl in try(vrf.domain_lists, []) : dl => {} } : null
      } } : null
    }
  } : null

  # lldpInst attributes
  lldp_hold_time                   = try(local.device_config[each.key].lldp.holdtime, null)
  lldp_init_delay_time             = try(local.device_config[each.key].lldp.reinit, null)
  lldp_transmit_frequency          = try(local.device_config[each.key].lldp.timer, null)
  lldp_optional_tlv_select         = try(local.device_config[each.key].lldp.tlv_select, null)
  lldp_port_id_sub_type            = try(local.device_config[each.key].lldp.portid_subtype, null)
  lldp_advertise_system_chassis_id = try(local.device_config[each.key].lldp.chassis_id, null) == null ? null : (try(local.device_config[each.key].lldp.chassis_id) ? "enabled" : "disabled")
  lldp_port_channel                = try(local.device_config[each.key].lldp.port_channel, null) == null ? null : (try(local.device_config[each.key].lldp.port_channel) ? "enabled" : "disabled")

  # lldpIf nested map
  lldp_interfaces = length(try(local.lldp_interfaces_by_device[each.key], [])) > 0 ? { for entry in try(local.lldp_interfaces_by_device[each.key], []) : entry.interface_id => {
    admin_receive_state  = try(entry.lldp_receive, null) == null ? null : (entry.lldp_receive ? "enabled" : "disabled")
    admin_transmit_state = try(entry.lldp_transmit, null) == null ? null : (entry.lldp_transmit ? "enabled" : "disabled")
    port_dcbxp_version   = try(entry.lldp_dcbx_version, null)
    tlv_management_ipv4  = try(entry.lldp_tlv_set_management_address, null)
    tlv_management_ipv6  = try(entry.lldp_tlv_set_management_address_ipv6, null)
    tlv_vlan             = try(entry.lldp_tlv_set_vlan, null)
  } } : null

  # udldInst attributes
  udld_aggressive       = try(local.device_config[each.key].udld.aggressive, null) == null ? null : (try(local.device_config[each.key].udld.aggressive) ? "enabled" : "disabled")
  udld_message_interval = try(local.device_config[each.key].udld.message_time, null)

  # udldPhysIf nested map
  udld_interfaces = length(try(local.udld_interfaces_by_device[each.key], [])) > 0 ? { for entry in try(local.udld_interfaces_by_device[each.key], []) : entry.interface_id => {
    admin_state = try(entry.udld, null) == null ? null : (entry.udld ? "port-enabled" : "port-default")
    aggressive  = try(entry.udld_aggressive, null) == null ? null : (entry.udld_aggressive ? "enabled" : "disabled")
  } } : null

  # lacpInst attributes
  lacp_front_panel_port_numbering = try(local.device_config[each.key].lacp.port_number_front_panel, null) == null ? null : (try(local.device_config[each.key].lacp.port_number_front_panel) ? "enable" : "disable")
  lacp_system_priority            = try(local.device_config[each.key].lacp.system_priority, null)
  lacp_system_role                = try(local.device_config[each.key].lacp.system_mac_role, null)
  lacp_system_mac                 = try(local.device_config[each.key].lacp.system_mac, null) == null ? null : upper(join(":", regexall("[0-9A-Fa-f]{2}", replace(local.device_config[each.key].lacp.system_mac, "/[^0-9A-Fa-f]/", ""))))

  # lacpIf nested map
  lacp_interfaces = length(try(local.lacp_interfaces_by_device[each.key], [])) > 0 ? { for entry in try(local.lacp_interfaces_by_device[each.key], []) : entry.interface_id => {
    priority      = try(entry.lacp_port_priority, null)
    transmit_rate = try(entry.lacp_rate, null)
  } } : null

  # nxapiInst attributes
  nxapi_vrf                               = try(local.device_config[each.key].system.nxapi.vrf, null)
  nxapi_http_port                         = try(local.device_config[each.key].system.nxapi.http_port, null)
  nxapi_https_port                        = try(local.device_config[each.key].system.nxapi.https_port, null)
  nxapi_idle_timeout                      = try(local.device_config[each.key].system.nxapi.idle_timeout, null)
  nxapi_certificate_enable                = try(local.device_config[each.key].system.nxapi.certificate_enable, null) == null ? null : try(local.device_config[each.key].system.nxapi.certificate_enable)
  nxapi_certificate_file                  = try(local.device_config[each.key].system.nxapi.certificate_httpscrt, null)
  nxapi_key_file                          = try(local.device_config[each.key].system.nxapi.certificate_httpskey, null)
  nxapi_encrypted_key_passphrase          = try(local.device_config[each.key].system.nxapi.certificate_httpskey_passphrase, null)
  nxapi_trustpoint                        = try(local.device_config[each.key].system.nxapi.certificate_trustpoint, null)
  nxapi_ssl_protocols                     = try(local.device_config[each.key].system.nxapi.ssl_protocols, null)
  nxapi_ssl_ciphers_weak                  = try(local.device_config[each.key].system.nxapi.ssl_ciphers_weak, null) == null ? null : try(local.device_config[each.key].system.nxapi.ssl_ciphers_weak)
  nxapi_client_certificate_authentication = try(local.device_config[each.key].system.nxapi.client_cert_auth, null)
  nxapi_sudi                              = try(local.device_config[each.key].system.nxapi.sudi, null) == null ? null : try(local.device_config[each.key].system.nxapi.sudi)

  # sasSas / sasSvcInstance / sasSController / sasFwSvcPolicy / sasDom (hypershield)
  service_instances = try(local.device_config[each.key].system.hypershield, null) != null ? { "hypershield" = {
    source_interface              = try(local.device_config[each.key].system.hypershield.source_interface_type, null) != null ? "${local.hypershield_source_interface_type_map[local.device_config[each.key].system.hypershield.source_interface_type]}${try(local.device_config[each.key].system.hypershield.source_interface_id, "")}" : null
    controller_https_proxy_server = try(local.device_config[each.key].system.hypershield.https_proxy, null)
    controller_https_proxy_port   = try(local.device_config[each.key].system.hypershield.https_proxy_port, null)
    firewall_policy_admin_state   = try(local.device_config[each.key].system.hypershield.firewall_in_service, null) == null ? null : (try(local.device_config[each.key].system.hypershield.firewall_in_service) ? "in-service" : "out-of-service")
    vrfs = length(try(local.device_config[each.key].system.hypershield.firewall_vrfs, [])) > 0 ? { for vrf in try(local.device_config[each.key].system.hypershield.firewall_vrfs, []) : vrf.name => {
      affinity = try(vrf.module_affinity, null)
    } } : null
  } } : null

  # spanErspanOriginIp attributes
  erspan_origin_ip_is_global      = try(local.device_config[each.key].system.erspan_origin_ip_address, null) != null ? true : null
  erspan_origin_ip_is_global_ipv6 = try(local.device_config[each.key].system.erspan_origin_ipv6_address, null) != null ? true : null
  erspan_origin_ip_address        = try(local.device_config[each.key].system.erspan_origin_ip_address, null)
  erspan_origin_ipv6_address      = try(local.device_config[each.key].system.erspan_origin_ipv6_address, null)

  # ttagTtagEntity / ttagTtagIf attributes
  ttag_marker_interval = try(local.device_config[each.key].system.ttag_marker_interval, null)

  ttag_interfaces = length(try(local.ttag_interfaces_by_device[each.key], [])) > 0 ? { for entry in try(local.ttag_interfaces_by_device[each.key], []) : entry.interface_id => {
    ttag        = try(entry.ttag, null)
    ttag_inner  = try(entry.ttag_inner, null)
    ttag_marker = try(entry.ttag_marker, null)
    ttag_strip  = try(entry.ttag_strip, null)
  } } : null

  # commSsh attributes
  ssh_ciphers                      = try(local.device_config[each.key].system.ssh.ciphers_all, null) == null ? null : (try(local.device_config[each.key].system.ssh.ciphers_all) ? "yes" : "no")
  ssh_enable_weak_ciphers          = try(local.device_config[each.key].system.ssh.ciphers_weak, null) == null ? null : (try(local.device_config[each.key].system.ssh.ciphers_weak) ? "yes" : "no")
  ssh_key_exchange_algorithms      = try(local.device_config[each.key].system.ssh.kexalgos_all, null) == null ? null : (try(local.device_config[each.key].system.ssh.kexalgos_all) ? "yes" : "no")
  ssh_key_types                    = try(local.device_config[each.key].system.ssh.keytypes_all, null) == null ? null : (try(local.device_config[each.key].system.ssh.keytypes_all) ? "yes" : "no")
  ssh_login_attempts               = try(local.device_config[each.key].system.ssh.login_attempts, null)
  ssh_login_grace_time             = try(local.device_config[each.key].system.ssh.login_gracetime, null)
  ssh_message_authentication_codes = try(local.device_config[each.key].system.ssh.macs_all, null) == null ? null : (try(local.device_config[each.key].system.ssh.macs_all) ? "yes" : "no")
  ssh_port                         = try(local.device_config[each.key].system.ssh.port, null)

  # commSshKey nested map
  ssh_keys = length(try(local.device_config[each.key].system.ssh.keys, [])) > 0 ? { for key in try(local.device_config[each.key].system.ssh.keys, []) : key.type => {
    key_length = try(key.key_length, null)
  } } : null

  # grpcInst attributes (CLI: grpc ...)
  grpc_certificate             = try(local.device_config[each.key].system.grpc.certificate, null)
  grpc_client_root_certificate = try(local.device_config[each.key].system.grpc.client_root_certificate, null)
  grpc_port                    = try(local.device_config[each.key].system.grpc.port, null)
  grpc_vrf                     = try(local.device_config[each.key].system.grpc.use_vrf, null)

  # grpcGnmi attributes (CLI: grpc gnmi ...)
  grpc_gnmi_filter_file                  = try(local.device_config[each.key].system.grpc.gnmi_subscription_filter_file, null)
  grpc_gnmi_filter_md5_hash              = try(local.device_config[each.key].system.grpc.gnmi_subscription_filter_file_md5, null)
  grpc_gnmi_keepalive_timeout            = try(local.device_config[each.key].system.grpc.gnmi_keepalive_timeout, null)
  grpc_gnmi_max_concurrent_calls         = try(local.device_config[each.key].system.grpc.gnmi_max_concurrent_calls, null)
  grpc_gnmi_merge_subscriptions          = try(local.device_config[each.key].system.grpc.gnmi_subscription_merge, null)
  grpc_gnmi_min_sample_interval          = try(local.device_config[each.key].system.grpc.gnmi_subscription_target_defined_min_interval, null)
  grpc_gnmi_subscription_query_condition = try(local.device_config[each.key].system.grpc.gnmi_subscription_query_condition, null)

  # pvlanPrivateVlan attributes
  pvlan_fex_trunk = try(local.device_config[each.key].system.private_vlan_fex_trunk, null) == null ? null : (try(local.device_config[each.key].system.private_vlan_fex_trunk) ? "enabled" : "disabled")

  # pvlanVlan nested map
  pvlans = length(try(local.pvlan_vlans[each.key], [])) > 0 ? { for vlan in try(local.device_config[each.key].vlan.vlans, []) : "vlan-${vlan.id}" => {
    type        = try(vlan.private_vlan_type, null)
    association = try(provider::utils::normalize_vlans(try(vlan.private_vlan_association), "string-nxos"), null)
  } if try(vlan.private_vlan_type, null) != null } : null

  # pvlanIf nested map
  pvlan_interfaces = length(try(local.pvlan_interfaces_by_device[each.key], [])) > 0 ? { for entry in try(local.pvlan_interfaces_by_device[each.key], []) : entry.interface_id => {
    access_promiscuous_primary_vlan    = try(entry.mapping_primary_vlan, null) != null ? "vlan-${entry.mapping_primary_vlan}" : null
    access_promiscuous_secondary_vlans = try(entry.mapping_secondary_vlans, null)
    access_secondary_primary_vlan      = try(entry.host_association_primary_vlan, null) != null ? "vlan-${entry.host_association_primary_vlan}" : null
    access_secondary_secondary_vlan    = try(entry.host_association_secondary_vlan, null) != null ? "vlan-${entry.host_association_secondary_vlan}" : null
    trunk_native_vlan                  = try(entry.trunk_native_vlan, null) != null ? "vlan-${entry.trunk_native_vlan}" : null
    trunk_allowed_vlans                = try(entry.trunk_allowed_vlans, null)
    trunk_promiscuous_mappings = length(try(entry.trunk_promiscuous_mappings, [])) > 0 ? { for mapping in try(entry.trunk_promiscuous_mappings, []) : "vlan-${mapping.primary_vlan}" => {
      secondary_vlans = try(provider::utils::normalize_vlans(try(mapping.secondary_vlans), "string-nxos"), null)
    } } : null
    trunk_secondary_associations = length(try(entry.trunk_secondary_associations, [])) > 0 ? { for assoc in try(entry.trunk_secondary_associations, []) : "vlan-${assoc.primary_vlan}" => {
      secondary_vlan = try(assoc.secondary_vlan, null) != null ? "vlan-${assoc.secondary_vlan}" : null
    } } : null
  } } : null

  # pvlanSvi nested map
  pvlan_svis = length(try(local.pvlan_svis_by_device[each.key], [])) > 0 ? { for entry in try(local.pvlan_svis_by_device[each.key], []) : entry.interface_id => {
    secondary_vlans = try(entry.secondary_vlans, null)
  } } : null

  # srcintfSsh nested map (CLI: ip ssh source-interface <intf> vrf <vrf>)
  ssh_source_interfaces = length(try(local.device_config[each.key].system.ip_ssh_source_interfaces, [])) > 0 ? { for s in try(local.device_config[each.key].system.ip_ssh_source_interfaces, []) : s.vrf => {
    source_interface = try(s.source_interface_type, null) != null ? "${local.intf_prefix_map[try(s.source_interface_type)]}${try(s.source_interface_id, "")}" : null
  } } : null

  # srcintfFtp nested map (CLI: ip ftp source-interface <intf> vrf <vrf>)
  ftp_source_interfaces = length(try(local.device_config[each.key].system.ip_ftp_source_interfaces, [])) > 0 ? { for s in try(local.device_config[each.key].system.ip_ftp_source_interfaces, []) : s.vrf => {
    source_interface = try(s.source_interface_type, null) != null ? "${local.intf_prefix_map[try(s.source_interface_type)]}${try(s.source_interface_id, "")}" : null
  } } : null

  # smartcardPasswdEncrypt attributes (CLI: feature password encryption aes [tam])
  password_encryption_admin_state = try(local.device_config[each.key].feature.password_encryption_aes, null) == null ? null : (try(local.device_config[each.key].feature.password_encryption_aes) ? "enabled" : "disabled")
  password_encryption_use_tam     = try(local.device_config[each.key].feature.password_encryption_aes_tam, null) == null ? null : (try(local.device_config[each.key].feature.password_encryption_aes_tam) ? "enabled" : "disabled")

  # acllogLogCache attributes (CLI: acllog match-log-level, logging ip access-list ...)
  acl_log_detailed        = try(local.device_config[each.key].system.logging_ip_access_list.detailed, null)
  acl_log_entries         = try(local.device_config[each.key].system.logging_ip_access_list.cache_entries, null)
  acl_log_include_mac     = try(local.device_config[each.key].system.logging_ip_access_list.include_mac, null)
  acl_log_include_sgt     = try(local.device_config[each.key].system.logging_ip_access_list.include_sgt, null)
  acl_log_interval        = try(local.device_config[each.key].system.logging_ip_access_list.cache_interval, null)
  acl_log_match_log_level = try(local.device_config[each.key].system.acllog_match_log_level, null)
  acl_log_threshold       = try(local.device_config[each.key].system.logging_ip_access_list.cache_threshold, null)

  # ngmvpnEntity/ngmvpnInst attributes (CLI: ip multicast overlay-spt-only, ip multicast overlay-distributed-dr)
  ngmvpn_admin_state            = try(local.ngmvpn_configured[each.key], false) ? "enabled" : null
  ngmvpn_instance_admin_state   = try(local.ngmvpn_configured[each.key], false) ? "enabled" : null
  ngmvpn_overlay_distributed_dr = try(local.device_config[each.key].system.ip_multicast_overlay_distributed_dr, null)
  ngmvpn_overlay_spt_only       = try(local.device_config[each.key].system.ip_multicast_overlay_spt_only, null)

  # ngmvpnDom nested map (CLI: vrf context <vrf> > vni <vni> l3 > mdt v4|v6 vxlan)
  ngmvpn_vrfs = length(try(local.ngmvpn_vrfs_by_device[each.key], [])) > 0 ? { for vrf in try(local.ngmvpn_vrfs_by_device[each.key], []) : vrf.name => {
    mdt_v4_vxlan = try(vrf.mdt_v4_vxlan, null)
    mdt_v6_vxlan = try(vrf.mdt_v6_vxlan, null)
  } } : null

  # mribConfig attributes (CLI: ip multicast multipath, ip multicast rpf prefer-nbr, ip routing multicast holddown, ip routing multicast mfdm-buffer-route-count)
  # The device ignores Mode unless ModeEnable is enabled, holddown 0 (disable-init-phase) is stored with holdEnable disabled,
  # and mfdmType only selects the equivalent "ip" or "ipv4" keyword of mfdm-buffer-route-count.
  mrib_multipath_mode             = try(local.mrib_multipath_mode_map[try(local.device_config[each.key].system.ip_multicast_multipath)], null)
  mrib_multipath_mode_admin_state = try(local.device_config[each.key].system.ip_multicast_multipath, null) != null ? "enabled" : null
  mrib_multipath_resilient        = try(local.device_config[each.key].system.ip_multicast_multipath_resilient, null)
  mrib_rpf_prefer_pim_neighbor    = try(local.device_config[each.key].system.ip_multicast_rpf_prefer_nbr, null)
  mrib_holddown                   = try(local.device_config[each.key].system.ip_routing_multicast_holddown, null)
  mrib_holddown_admin_state       = try(local.device_config[each.key].system.ip_routing_multicast_holddown, null) == null ? null : (try(local.device_config[each.key].system.ip_routing_multicast_holddown) == 0 ? "disabled" : "enabled")
  mrib_mfdm_buffer_route_size     = try(local.device_config[each.key].system.ip_routing_multicast_mfdm_buffer_route_count, null)
  mrib_mfdm_buffer_route_type     = try(local.device_config[each.key].system.ip_routing_multicast_mfdm_buffer_route_count, null) != null ? "mfdmip" : null

  # l2ribEvpnMACmob attributes (CLI: l2rib dup-host-mac-detection, l2rib dup-host-mac-recovery)
  l2rib_duplicate_mac_detection_moves      = try(local.device_config[each.key].system.l2rib.dup_host_mac_detection_moves, null)
  l2rib_duplicate_mac_detection_duration   = try(local.device_config[each.key].system.l2rib.dup_host_mac_detection_duration, null)
  l2rib_duplicate_mac_recovery_timeout     = try(local.device_config[each.key].system.l2rib.dup_host_mac_recovery_timeout, null)
  l2rib_duplicate_mac_recovery_retry_count = try(local.device_config[each.key].system.l2rib.dup_host_mac_recovery_retry_count, null)

  # ngoamInstallAcl / ngoamLoopDetection attributes (CLI: ngoam install acl, ngoam loop-detection)
  ngoam_install_acl                            = try(local.device_config[each.key].system.ngoam.install_acl, null)
  ngoam_loop_detection                         = try(local.device_config[each.key].system.ngoam.loop_detection, null)
  ngoam_loop_detection_periodic_probe_interval = try(local.device_config[each.key].system.ngoam.loop_detection_periodic_probe_interval, null)
  ngoam_loop_detection_port_recovery_interval  = try(local.device_config[each.key].system.ngoam.loop_detection_port_recovery_interval, null)

  # ngoamDisabled nested map (CLI: ngoam loop-detection > disable vlan <vlan-range> [port <port-range>])
  ngoam_loop_detection_disabled_vlans = length(try(local.device_config[each.key].system.ngoam.loop_detection_disable_vlans, [])) > 0 ? { for entry in try(local.device_config[each.key].system.ngoam.loop_detection_disable_vlans, []) :
    provider::utils::normalize_vlans(entry.vlans, "string-nxos") => {
      port = length(try(entry.ports, [])) > 0 ? join(",", [for p in try(entry.ports, []) : "${p.interface_type}${p.interface_id}"]) : null
    }
  } : null

  # mplsIf nested map (CLI: mpls ip forwarding)
  mpls_interfaces = length(try(local.mpls_interfaces_by_device[each.key], [])) > 0 ? { for entry in try(local.mpls_interfaces_by_device[each.key], []) : entry.interface_id => {} } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_access_list.access_list,
    nxos_feature.feature,
    nxos_loopback_interface.loopback_interface,
    nxos_physical_interface.physical_interface,
    nxos_port_channel_interface.port_channel_interface,
    nxos_subinterface.subinterface,
    nxos_svi_interface.svi_interface,
    nxos_vpc.vpc,
    nxos_vrf.vrf,
  ]
}
