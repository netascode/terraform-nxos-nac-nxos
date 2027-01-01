locals {
  interfaces_port_channels = flatten([
    for device in local.devices : [
      for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        key                                     = format("%s/%s", device.name, int.id)
        device                                  = device.name
        id                                      = int.id
        type                                    = "po"
        vrf                                     = try(int.vrf, "default")
        ospf_process_name                       = try(int.ospf.process, null)
        ospf_advertise_secondaries              = try(int.ospf.advertise_secondaries, null)
        ospf_area                               = try(int.ospf.area, null)
        ospf_bfd                                = try(int.ospf.bfd, null) == null ? null : (try(int.ospf.bfd) ? "enabled" : "disabled")
        ospf_cost                               = try(int.ospf.cost, null)
        ospf_dead_interval                      = try(int.ospf.dead_interval, null)
        ospf_hello_interval                     = try(int.ospf.hello_interval, null)
        ospf_network_type                       = try(int.ospf.network, null)
        ospf_passive                            = try(int.ospf.passive_interface, null) == null ? null : (try(int.ospf.passive_interface) ? "enabled" : "disabled")
        ospf_priority                           = try(int.ospf.priority, null)
        ospf_authentication_key                 = try(int.ospf.authentication_key, null)
        ospf_authentication_key_id              = try(int.ospf.message_digest_key_id, null)
        ospf_authentication_key_secure_mode     = try(int.ospf.authentication_key_secure_mode, null)
        ospf_authentication_keychain            = try(int.ospf.authentication_key_chain, null)
        ospf_authentication_md5_key             = try(int.ospf.message_digest_key, null)
        ospf_authentication_md5_key_secure_mode = try(int.ospf.message_digest_key_secure_mode, null)
        ospf_authentication_type                = try(int.ospf.authentication, null)
        ospf_advertise_subnet                   = try(int.ospf.advertise_subnet, false)
        ospf_mtu_ignore                         = try(int.ospf.mtu_ignore, false)
        ospf_node_flag                          = try(int.ospf.prefix_attributes_n_flag_clear, null)
        ospf_retransmit_interval                = try(int.ospf.retransmit_interval, null)
        ospf_transmit_delay                     = try(int.ospf.transmit_delay, null)
        ospfv3_process                          = try(int.ospfv3.process, null)
        ospfv3_advertise_secondaries            = try(int.ospfv3.advertise_secondaries, null)
        ospfv3_area                             = try(int.ospfv3.area, null)
        ospfv3_bfd                              = try(int.ospfv3.bfd, null) == null ? null : (try(int.ospfv3.bfd) ? "enabled" : "disabled")
        ospfv3_cost                             = try(int.ospfv3.cost, null)
        ospfv3_dead_interval                    = try(int.ospfv3.dead_interval, null)
        ospfv3_hello_interval                   = try(int.ospfv3.hello_interval, null)
        ospfv3_network_type                     = try(int.ospfv3.network, null)
        ospfv3_passive_interface                = try(int.ospfv3.passive_interface, null) == null ? null : (try(int.ospfv3.passive_interface) ? "enabled" : "disabled")
        ospfv3_priority                         = try(int.ospfv3.priority, null)
        ospfv3_instance_id                      = try(int.ospfv3.instance_id, null)
        ospfv3_mtu_ignore                       = try(int.ospfv3.mtu_ignore, null)
        ospfv3_retransmit_interval              = try(int.ospfv3.retransmit_interval, null)
        ospfv3_transmit_delay                   = try(int.ospfv3.transmit_delay, null)
        pim_bfd                                 = try(int.pim.bfd, null)
        pim_dr_priority                         = try(int.pim.dr_priority, null)
        pim_passive                             = try(int.pim.passive, null)
        pim_sparse_mode                         = try(int.pim.sparse_mode, null)
        isis_instance_name                      = try(int.isis.instance_name, null)
        isis_circuit_type                       = try(int.isis.circuit_type, null)
        isis_ipv4                               = try(int.isis.ipv4, null)
        isis_ipv6                               = try(int.isis.ipv6, null)
        isis_network_point_to_point             = try(int.isis.network_point_to_point, null)
        isis_passive_interface                  = try(int.isis.passive_interface, null)
        isis_metric_l1                          = try(int.isis.metric_level_1, null)
        isis_metric_l2                          = try(int.isis.metric_level_2, null)
        isis_ipv6_metric_l1                     = try(int.isis.ipv6_metric_level_1, null)
        isis_ipv6_metric_l2                     = try(int.isis.ipv6_metric_level_2, null)
        isis_priority_l1                        = try(int.isis.priority_level_1, null)
        isis_priority_l2                        = try(int.isis.priority_level_2, null)
        isis_hello_interval                     = try(int.isis.hello_interval, null)
        isis_hello_interval_l1                  = try(int.isis.hello_interval_level_1, null)
        isis_hello_interval_l2                  = try(int.isis.hello_interval_level_2, null)
        isis_hello_multiplier                   = try(int.isis.hello_multiplier, null)
        isis_hello_multiplier_l1                = try(int.isis.hello_multiplier_level_1, null)
        isis_hello_multiplier_l2                = try(int.isis.hello_multiplier_level_2, null)
        isis_hello_padding                      = try(int.isis.hello_padding, null)
        isis_authentication_check               = try(int.isis.authentication_check, null)
        isis_authentication_check_level_1       = try(int.isis.authentication_check_level_1, null)
        isis_authentication_check_level_2       = try(int.isis.authentication_check_level_2, null)
        isis_authentication_key_chain           = try(int.isis.authentication_key_chain, null)
        isis_authentication_key_chain_level_1   = try(int.isis.authentication_key_chain_level_1, null)
        isis_authentication_key_chain_level_2   = try(int.isis.authentication_key_chain_level_2, null)
        isis_authentication_type                = try(int.isis.authentication_type, null)
        isis_authentication_type_level_1        = try(int.isis.authentication_type_level_1, null)
        isis_authentication_type_level_2        = try(int.isis.authentication_type_level_2, null)
        isis_mtu_check                          = try(int.isis.mtu_check, null)
        isis_mtu_check_l1                       = try(int.isis.mtu_check_level_1, null)
        isis_mtu_check_l2                       = try(int.isis.mtu_check_level_2, null)
        isis_bfd                                = try(int.isis.bfd, null) == null ? null : (try(int.isis.bfd) ? "enabled" : "disabled")
        isis_ipv6_bfd                           = try(int.isis.ipv6_bfd, null) == null ? null : (try(int.isis.ipv6_bfd) ? "enabled" : "disabled")
        isis_csnp_interval_l1                   = try(int.isis.csnp_interval_level_1, null)
        isis_csnp_interval_l2                   = try(int.isis.csnp_interval_level_2, null)
        isis_lsp_interval                       = try(int.isis.lsp_interval, null)
        isis_retransmit_interval                = try(int.isis.retransmit_interval, null)
        isis_retransmit_throttle_interval       = try(int.isis.retransmit_throttle_interval, null)
        isis_mesh_group                         = try(int.isis.mesh_group, null)
        isis_mesh_group_blocked                 = try(int.isis.mesh_group_blocked, null)
        isis_n_flag_clear                       = try(int.isis.prefix_attributes_n_flag_clear, null)
        isis_suppress_prefix                    = try(int.isis.suppressed, null)
        eigrp_instance_name                     = try(int.eigrp.instance_name, null)
        eigrp_address_families                  = concat(try(int.eigrp.address_families, []), try(int.eigrp.instance_name, null) != null && length(try(int.eigrp.address_families, [])) == 0 ? [{ address_family = "ipv4-unicast" }] : [])
      }
    ]
  ])

  port_channel_members = { for m in flatten([
    for device in local.devices : [
      for eth in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device       = device.name
        port_channel = "po${eth.channel_group}"
        interface_dn = "sys/intf/phys-[eth${eth.id}]"
        force        = try(eth.channel_group_force, true)
      } if try(eth.channel_group, null) != null && contains([for pc in try(local.device_config[device.name].interfaces.port_channels, []) : pc.id], eth.channel_group)
    ]
  ]) : "${m.device}/${m.port_channel}/${m.interface_dn}" => m }
  port_channel_interface_devices = { for device in local.devices : device.name => device.name
  if length(try(local.device_config[device.name].interfaces.port_channels, [])) > 0 }
}

resource "nxos_port_channel_interface" "port_channel_interface" {
  for_each = local.port_channel_interface_devices
  device   = each.key
  port_channel_interfaces = length(try(local.device_config[each.key].interfaces.port_channels, [])) > 0 ? { for int in try(local.device_config[each.key].interfaces.port_channels, []) : "po${int.id}" => {
    port_channel_mode  = try([for eth in try(local.device_config[each.key].interfaces.ethernets, []) : try(eth.channel_group_mode, null) if try(eth.channel_group, null) == int.id][0], null)
    minimum_links      = try(int.lacp_min_links, null)
    maximum_links      = try(int.lacp_max_bundle, null)
    suspend_individual = try(int.lacp_suspend_individual, null) != null ? (try(int.lacp_suspend_individual) ? "enable" : "disable") : null
    access_vlan        = !try(int.switchport.enabled, local.default_switchport_enabled[each.key]) ? "unknown" : try(int.switchport.access_vlan, null) != null ? "vlan-${int.switchport.access_vlan}" : null
    admin_state        = try(int.shutdown, null) != null ? (try(int.shutdown) ? "down" : "up") : "up"
    auto_negotiation   = try(local.interface_negotiate_auto_map[try(int.negotiate_auto)], try(int.negotiate_auto, null))
    bandwidth          = try(int.bandwidth, null)
    delay              = try(int.delay, null)
    description        = try(int.description, null)
    duplex             = try(int.duplex, null)
    layer              = !try(int.switchport.enabled, local.default_switchport_enabled[each.key]) ? "Layer3" : "Layer2"
    link_logging       = try(int.logging_event_port_link_status, null) != null ? (try(int.logging_event_port_link_status) ? "enable" : "disable") : null
    medium             = try(int.medium, null)
    mode               = try(local.switchport_mode_map[try(int.switchport.mode)], try(int.switchport.mode, null))
    # The MTU is always written (default 1500), as NX-OS only reports admin_mtu once an MTU has been written; vPC peer-links reject MTU config
    mtu                  = try(local.device_config[each.key].vpc.peer_link_port_channel, null) == int.id ? try(int.mtu, null) : try(int.mtu, 1500)
    native_vlan          = !try(int.switchport.enabled, local.default_switchport_enabled[each.key]) ? "unknown" : try(int.switchport.trunk_native_vlan, null) != null ? "vlan-${int.switchport.trunk_native_vlan}" : null
    speed                = try(local.interface_speed_map[try(int.speed)], try(int.speed, null))
    trunk_vlans          = !try(int.switchport.enabled, local.default_switchport_enabled[each.key]) ? "1-4094" : try(provider::utils::normalize_vlans(try(int.switchport.trunk_allowed_vlans), "string-nxos"), null)
    dot1q_ethertype      = try(int.dot1q_ethertype, null)
    graceful_convergence = try(int.lacp_graceful_convergence, null) != null ? (try(int.lacp_graceful_convergence) ? "enable" : "disable") : null
    hash_distribution    = try(int.port_channel_hash_distribution, null)
    itu_channel          = try(int.itu_channel, null)
    lacp_delay_mode      = try(int.lacp_mode_delay, null) != null ? (try(int.lacp_mode_delay) ? "enable" : "disable") : null
    lacp_vpc_convergence = try(int.lacp_vpc_convergence, null) != null ? (try(int.lacp_vpc_convergence) ? "enable" : "disable") : null
    link_debounce_down   = try(int.link_debounce_time, null)
    load_defer           = try(int.port_channel_load_defer, null) != null ? (try(int.port_channel_load_defer) ? "enable" : "disable") : null
    mdix                 = try(int.mdix, null)
    router_mac           = try(int.mac_address, null)
    snmp_trap_state      = try(int.snmp_trap_link_status, null) != null ? (try(int.snmp_trap_link_status) ? "enable" : "disable") : null
    squelch              = try(int.squelch, null) != null ? (try(int.squelch) ? "enable" : "disable") : null
    transmission_mode    = try(int.switchport.monitor, null) == null ? null : (try(int.switchport.monitor) ? "trans-port" : "not-a-trans-port")
    trunk_logging        = try(int.logging_event_port_trunk_status, null) != null ? (try(int.logging_event_port_trunk_status) ? "enable" : "disable") : null
    auto_exclude_vlans   = try(provider::utils::normalize_vlans(try(int.switchport.autostate_exclude_vlans), "string-nxos"), null)
    switchport_block     = try(int.switchport.block, null) != null ? join(",", sort(try(int.switchport.block, []))) : null
    switchport_isolated  = try(int.switchport.isolated, null) == null ? null : (try(int.switchport.isolated) ? "enable" : "disable")
    switchport_mac_learn = try(int.switchport.mac_learning, null) == null ? null : (try(int.switchport.mac_learning) ? "enable" : "disable")
    # Not managed on vPC peer-links: they reject MTU config, so whether NX-OS reports admin_mtu depends on the interface history
    user_configured_flags = try(local.device_config[each.key].vpc.peer_link_port_channel, null) == int.id ? null : join(",", sort(compact([
      "admin_layer",
      # admin_mtu is reported once an MTU has been written, which the module always does
      "admin_mtu",
      try(int.mac_address, null) != null ? "admin_router_mac" : "",
      try(int.shutdown, null) != null || !try(int.switchport.enabled, local.default_switchport_enabled[each.key]) ? "admin_state" : "",
    ])))
    vrf_dn                                              = !try(int.switchport.enabled, local.default_switchport_enabled[each.key]) ? "sys/inst-${try(int.vrf, "default")}" : null
    buffer_boost                                        = try(int.buffer_boost, null) == null ? null : (try(int.buffer_boost) ? "enable" : "disable")
    flow_control_receive                                = try(int.flowcontrol_receive, null)
    flow_control_send                                   = try(int.flowcontrol_send, null)
    shut_down_lan                                       = try(int.shutdown_lan, null) == null ? null : (try(int.shutdown_lan) ? "enable" : "disable")
    storm_control_action                                = try(int.storm_control.action[0], null)
    storm_control_action_1                              = try(int.storm_control.action[1], null)
    storm_control_action_2                              = try(int.storm_control.action[2], null)
    storm_control_broadcast_level                       = try(format("%f", int.storm_control.broadcast_level[0]), null)
    storm_control_broadcast_level_1                     = try(format("%f", int.storm_control.broadcast_level[1]), null)
    storm_control_broadcast_level_2                     = try(format("%f", int.storm_control.broadcast_level[2]), null)
    storm_control_broadcast_packets_per_second          = try(int.storm_control.broadcast_pps, null)
    storm_control_multicast_level                       = try(format("%f", int.storm_control.multicast_level[0]), null)
    storm_control_multicast_level_1                     = try(format("%f", int.storm_control.multicast_level[1]), null)
    storm_control_multicast_level_2                     = try(format("%f", int.storm_control.multicast_level[2]), null)
    storm_control_multicast_packets_per_second          = try(int.storm_control.multicast_pps, null)
    storm_control_unicast_level                         = try(format("%f", int.storm_control.unicast_level[0]), null)
    storm_control_unicast_level_1                       = try(format("%f", int.storm_control.unicast_level[1]), null)
    storm_control_unicast_level_2                       = try(format("%f", int.storm_control.unicast_level[2]), null)
    storm_control_unicast_packets_per_second            = try(int.storm_control.unicast_pps, null)
    load_interval_counter_1                             = try(int.load_interval_counter_1, null)
    load_interval_counter_2                             = try(int.load_interval_counter_2, null)
    load_interval_counter_3                             = try(int.load_interval_counter_3, null)
    multisite_interface_tracking                        = try(int.evpn_multisite_dci_tracking, null) == true ? "dci" : try(int.evpn_multisite_fabric_tracking, null) == true ? "fabric" : null
    evpn_multihoming_core_tracking                      = try(int.evpn_multihoming_core_tracking, null) == null ? null : (try(int.evpn_multihoming_core_tracking) ? "enabled" : "disabled")
    port_type_fabric                                    = try(int.port_type_fabric, null) == null ? null : (try(int.port_type_fabric) ? "yes" : "no")
    priority_flow_control_mode                          = try(int.priority_flow_control_mode, null)
    priority_flow_control_send_tlv                      = try(int.priority_flow_control_send_tlv, null)
    priority_flow_control_watchdog_interval             = try(int.priority_flow_control_watch_dog_interval, null) == null ? null : (try(int.priority_flow_control_watch_dog_interval) ? "on" : "off")
    priority_flow_control_watchdog_disable_action       = try(int.priority_flow_control_watch_dog_disable_action, null)
    priority_flow_control_watchdog_interface_multiplier = try(int.priority_flow_control_watch_dog_interface_multiplier, null)
    vlan_mapping_enable                                 = try(int.switchport.vlan_mapping.enable, null)
    selective_qinq_all                                  = try(int.switchport.vlan_mapping.dot1q_tunnel_all, null)
    selective_qinq_outer_vlan_id                        = try(int.switchport.vlan_mapping.dot1q_tunnel_all, false) && try(int.switchport.vlan_mapping.dot1q_tunnel, null) != null ? "vlan-${int.switchport.vlan_mapping.dot1q_tunnel}" : null
    selective_qinq_mappings = !try(int.switchport.vlan_mapping.dot1q_tunnel_all, false) && try(int.switchport.vlan_mapping.dot1q_tunnel, null) != null && try(int.switchport.vlan_mapping.dot1q_tunnel_vlans, null) != null ? {
      "vlan-${int.switchport.vlan_mapping.dot1q_tunnel}" = {
        vlans = provider::utils::normalize_vlans(int.switchport.vlan_mapping.dot1q_tunnel_vlans, "string-nxos")
      }
    } : null
    vlan_mappings = length(try(int.switchport.vlan_mapping.vlans, [])) > 0 ? { for mapping in try(int.switchport.vlan_mapping.vlans, []) : "vlan-${mapping.vlan}" => {
      translated_vlan_id = try(mapping.translated_vlan, null) != null ? "vlan-${mapping.translated_vlan}" : null
      inner_vlan_id      = try(mapping.inner_vlan, null) != null ? "vlan-${mapping.inner_vlan}" : "vlan-0"
      rx_only            = try(mapping.rx, null)
    } } : null
  } } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_keychain.keychain,
    nxos_nvo.evpn_multihoming,
    nxos_nvo.evpn_multisite_border_gateway,
    nxos_physical_interface.physical_interface,
    nxos_vrf.vrf,
  ]
}

# Each member joins its port-channel in its own resource instance, as members need different orders: an interface joins
# after its own settings were updated (NX-OS rejects most changes on members), and leaves before they are updated, which
# Terraform does when destroying an instance before updating the resources it depends on. The reset deletion policy
# only deletes the membership, not the port-channel. Members join with force by default, so they take the settings of
# their port-channel, which the module therefore does not copy to member interfaces (only an MTU or switchport mode
# configured on the member itself is sent, the latter with Layer 2, as routed ports reject a switchport mode).
resource "nxos_port_channel_interface" "member" {
  for_each        = local.port_channel_members
  device          = each.value.device
  deletion_policy = "reset"
  port_channel_interfaces = {
    (each.value.port_channel) = {
      members = {
        (each.value.interface_dn) = {
          force = each.value.force
        }
      }
    }
  }

  depends_on = [
    nxos_physical_interface.physical_interface,
    nxos_port_channel_interface.port_channel_interface,
  ]
}

# A vPC ethernet segment requires the port-channel to be a vPC port-channel, which nxos_vpc configures after the
# port-channels. Every port-channel is listed, as removing an entry from the map deletes the port-channel, and the
# reset deletion policy keeps destroying this instance from deleting the port-channels created by the main instance.
resource "nxos_port_channel_interface" "ethernet_segment" {
  for_each        = local.port_channel_interface_devices
  device          = each.key
  deletion_policy = "reset"
  port_channel_interfaces = { for int in try(local.device_config[each.key].interfaces.port_channels, []) : "po${int.id}" => {
    ethernet_segment_type                     = try(int.ethernet_segment, null) == null ? null : (try(int.ethernet_segment.vpc, false) == true ? "vpc" : "native")
    ethernet_segment_identifier               = try(int.ethernet_segment.esi, null)
    ethernet_segment_system_mac               = try(int.ethernet_segment.esi_system_mac_address, null) == null ? null : upper(join(":", regexall("[0-9A-Fa-f]{2}", replace(int.ethernet_segment.esi_system_mac_address, "/[^0-9A-Fa-f]/", ""))))
    ethernet_segment_system_mac_inherit       = (try(int.ethernet_segment.esi_system_mac, null) == true || try(int.ethernet_segment.esi_system_mac_address, null) != null || try(int.ethernet_segment.esi_system_mac_local_identifier, null) != null) ? try(int.ethernet_segment.esi_system_mac_address, null) == null : null
    ethernet_segment_local_identifier         = try(int.ethernet_segment.esi_system_mac_local_identifier, null)
    ethernet_segment_local_identifier_inherit = (try(int.ethernet_segment.esi_system_mac, null) == true || try(int.ethernet_segment.esi_system_mac_address, null) != null || try(int.ethernet_segment.esi_system_mac_local_identifier, null) != null) ? try(int.ethernet_segment.esi_system_mac_local_identifier, null) == null : null
    ethernet_segment_tag                      = try(int.ethernet_segment.esi_tag, null)
  } }

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_nvo.evpn_multihoming,
    nxos_nvo.evpn_multisite_border_gateway,
    nxos_port_channel_interface.port_channel_interface,
    nxos_vpc.vpc,
  ]
}
