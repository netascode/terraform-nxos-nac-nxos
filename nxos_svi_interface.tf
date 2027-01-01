locals {
  interfaces_vlans = flatten([
    for device in local.devices : [
      for int in try(local.device_config[device.name].interfaces.vlans, []) : {
        key                                     = format("%s/%s", device.name, int.id)
        device                                  = device.name
        id                                      = int.id
        type                                    = "vlan"
        admin_state                             = try(int.shutdown, null)
        description                             = try(int.description, null)
        vrf                                     = try(int.vrf, "default")
        ip_address                              = try(int.ip.address, null)
        delay                                   = try(int.delay, null)
        bandwidth                               = try(int.bandwidth, null)
        ip_forward                              = try(int.ip.forward, null)
        ip_drop_glean                           = try(int.ip.drop_glean, null)
        medium                                  = try(int.medium, null)
        mtu                                     = try(int.mtu, null)
        fabric_forwarding_mode                  = try(int.fabric_forwarding_mode, null)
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
  svi_interface_devices = { for device in local.devices : device.name => device.name
  if length(try(local.device_config[device.name].interfaces.vlans, [])) > 0 }
}

resource "nxos_svi_interface" "svi_interface" {
  for_each = local.svi_interface_devices
  device   = each.key
  svi_interfaces = length(try(local.device_config[each.key].interfaces.vlans, [])) > 0 ? { for int in try(local.device_config[each.key].interfaces.vlans, []) : "vlan${int.id}" => {
    admin_state                    = try(int.shutdown, null) != null ? (try(int.shutdown) ? "down" : "up") : "up"
    bandwidth                      = try(int.bandwidth, null)
    delay                          = try(int.delay, null)
    description                    = try(int.description, null)
    medium                         = try(int.medium, null) == "broadcast" ? "bcast" : try(int.medium, null)
    mtu                            = try(int.mtu, null)
    vrf_dn                         = "sys/inst-${try(int.vrf, "default")}"
    multisite_interface_tracking   = try(int.evpn_multisite_dci_tracking, null) == true ? "dci" : try(int.evpn_multisite_fabric_tracking, null) == true ? "fabric" : null
    evpn_multihoming_core_tracking = try(int.evpn_multihoming_core_tracking, null) == null ? null : (try(int.evpn_multihoming_core_tracking) ? "enabled" : "disabled")
    autostate                      = try(int.autostate, null)
    carrier_delay                  = try(int.carrier_delay, null)
    inband_management              = try(int.management, null)
    load_interval_counter_1        = try(int.load_interval_counter_1, null)
    load_interval_counter_2        = try(int.load_interval_counter_2, null)
    load_interval_counter_3        = try(int.load_interval_counter_3, null)
    mac_address                    = try(int.mac_address, null)
    snmp_trap_link_status          = try(int.snmp_trap_link_status, null)
  } } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_bridge_domain.bridge_domain,
    nxos_keychain.keychain,
    nxos_nvo.evpn_multihoming,
    nxos_nvo.evpn_multisite_border_gateway,
    nxos_vrf.vrf,
  ]
}
