locals {
  netflow_devices = { for device in local.devices : device.name => device.name
    if length(try(local.device_config[device.name].netflow.hardware_profiles, [])) > 0 ||
  length(try(local.device_config[device.name].netflow.class_maps, [])) > 0 }
}

resource "nxos_netflow" "netflow" {
  for_each = local.netflow_devices
  device   = each.key

  hardware_profiles = length(try(local.device_config[each.key].netflow.hardware_profiles, [])) > 0 ? { for profile in try(local.device_config[each.key].netflow.hardware_profiles, []) : profile.name => {
    burst_interval_shift = try(profile.burst_interval_shift, null)
    export_interval      = try(profile.export_interval, null)
    ip_packet_id_shift   = try(profile.ip_packet_id_shift, null)
    mtu                  = try(profile.mtu, null)
    source_port          = try(profile.source_port, null)
  } } : null

  class_maps = length(try(local.device_config[each.key].netflow.class_maps, [])) > 0 ? { for cm in try(local.device_config[each.key].netflow.class_maps, []) : cm.name => {
    match_acls = length(try(cm.match_acls, [])) > 0 ? { for acl in try(cm.match_acls, []) : acl => {} } : null
  } } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
  ]
}
