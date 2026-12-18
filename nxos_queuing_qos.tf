locals {
  queuing_policy_interface_out_map = { for device in local.devices : device.name =>
    merge([
      for intf_type, intf_prefix in { "ethernets" = "eth", "port_channels" = "po" } : {
        for int in try(local.device_config[device.name].interfaces[intf_type], []) : "${intf_prefix}${int.id}" => {
          policy_map_name       = try(int.service_policy_type_queuing_output)
          policy_map_statistics = try(int.service_policy_type_queuing_output_statistics, null)
        } if try(int.service_policy_type_queuing_output, null) != null
      }
    ]...)
  }

  queuing_random_detect_threshold_map = {
    "burst-optimized" = "burst"
    "mesh-optimized"  = "mesh"
  }

  queuing_shape_unit_map = {
    "bps"     = "bps"
    "kbps"    = "kbps"
    "mbps"    = "mbps"
    "gbps"    = "gbps"
    "pps"     = "pps"
    "percent" = "pct"
  }
  queuing_qos_devices = { for device in local.devices : device.name => device.name
    if try(local.device_config[device.name].qos.system_service_policy_queuing_output, null) != null ||
    length(try(local.device_config[device.name].qos.queuing_policy_maps, [])) > 0 ||
  length(local.queuing_policy_interface_out_map[device.name]) > 0 }
}

resource "nxos_queuing_qos" "queuing_qos" {
  for_each                   = local.queuing_qos_devices
  device                     = each.key
  system_out_policy_map_name = try(local.device_config[each.key].qos.system_service_policy_queuing_output, null)
  policy_map_statistics      = try(local.device_config[each.key].qos.system_service_policy_queuing_output_statistics, null)
  policy_maps = length(try(local.device_config[each.key].qos.queuing_policy_maps, [])) > 0 ? { for pm in try(local.device_config[each.key].qos.queuing_policy_maps, []) : pm.name => {
    match_type = try(pm.match_type, null)
    match_class_maps = length(try(pm.classes, [])) > 0 ? { for cls in try(pm.classes, []) : cls.name => {
      priority            = try(cls.priority_level, null)
      bandwidth           = try(cls.bandwidth_percent, null)
      remaining_bandwidth = try(cls.bandwidth_remaining_percent, null)
      shape_min_rate      = try(cls.shape_min, null)
      shape_min_rate_unit = try(local.queuing_shape_unit_map[cls.shape_min_unit], null)
      shape_max_rate      = try(cls.shape_max, null)
      shape_max_rate_unit = try(local.queuing_shape_unit_map[cls.shape_max_unit], null)
      queue_limit         = try(cls.queue_limit, null)
      queue_limit_unit    = try(cls.queue_limit_unit, null)
      queue_limit_dynamic = try(cls.queue_limit_dynamic, null)
      min_threshold       = try(cls.random_detect.minimum_threshold, null)
      min_threshold_unit  = try(cls.random_detect.minimum_threshold_unit, null)
      max_threshold       = try(cls.random_detect.maximum_threshold, null)
      max_threshold_unit  = try(cls.random_detect.maximum_threshold_unit, null)
      drop_availability   = try(cls.random_detect.drop_probability, null)
      weight              = try(cls.random_detect.weight, null)
      cap_average         = try(cls.random_detect.cap_average, null)
      optimization        = try(local.queuing_random_detect_threshold_map[cls.random_detect.threshold], null)
      random_detect_ecn   = try(cls.random_detect.ecn, null)
      queue_desired       = try(cls.afd.queue_desired, null)
      queue_desired_unit  = try(cls.afd.queue_desired_unit, null)
      afd_ecn             = try(cls.afd.ecn, null)
    } } : null
  } } : null
  policy_interface_out = length(local.queuing_policy_interface_out_map[each.key]) > 0 ? local.queuing_policy_interface_out_map[each.key] : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_physical_interface.physical_interface,
    nxos_port_channel_interface.port_channel_interface,
  ]
}
