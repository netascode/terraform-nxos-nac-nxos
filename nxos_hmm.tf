locals {
  hmm_interfaces_map = { for device in local.devices : device.name =>
    { for int in try(local.device_config[device.name].interfaces.vlans, []) : "vlan${int.id}" => {
      admin_state = null
      mode        = try(local.hmm_mode_map[try(int.fabric_forwarding_mode)], null)
      proxy       = try(int.fabric_forwarding_mode_anycast_gateway_proxy, null)
    } if try(int.fabric_forwarding_mode, null) != null || try(int.fabric_forwarding_mode_anycast_gateway_proxy, null) != null }
  }
  hmm_mode_map = {
    "anycast-gateway" = "anycastGW"
  }
  hmm_devices = { for device in local.devices : device.name => device.name
    if try(local.device_config[device.name].fabric_forwarding, null) != null ||
  length([for int in try(local.device_config[device.name].interfaces.vlans, []) : int if try(int.fabric_forwarding_mode, null) != null || try(int.fabric_forwarding_mode_anycast_gateway_proxy, null) != null]) > 0 }
}

resource "nxos_hmm" "hmm" {
  for_each                         = local.hmm_devices
  device                           = each.key
  admin_state                      = null
  instance_admin_state             = null
  anycast_mac                      = try(local.device_config[each.key].fabric_forwarding.anycast_gateway_mac, null) == null ? null : upper(join(":", regexall("[0-9A-Fa-f]{2}", replace(local.device_config[each.key].fabric_forwarding.anycast_gateway_mac, "/[^0-9A-Fa-f]/", ""))))
  administrative_distance          = try(local.device_config[each.key].fabric_forwarding.distance, null)
  limit_vlan_mac                   = try(local.device_config[each.key].fabric_forwarding.limit_vlan_mac, null)
  selective_host_probe             = try(local.device_config[each.key].fabric_forwarding.selective_host_probe, null) == null ? null : (try(local.device_config[each.key].fabric_forwarding.selective_host_probe) ? "yes" : "no")
  duplicate_host_detection_moves   = try(local.device_config[each.key].fabric_forwarding.dup_host_ip_addr_detection_moves, null)
  duplicate_host_detection_seconds = try(local.device_config[each.key].fabric_forwarding.dup_host_ip_addr_detection_seconds, null)
  duplicate_host_recovery_timeout  = try(local.device_config[each.key].fabric_forwarding.dup_host_recovery_timer_timeout, null)
  duplicate_host_recovery_count    = try(local.device_config[each.key].fabric_forwarding.dup_host_recovery_timer_recover_count, null)
  interfaces                       = length(local.hmm_interfaces_map[each.key]) > 0 ? local.hmm_interfaces_map[each.key] : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_svi_interface.svi_interface
  ]
}
