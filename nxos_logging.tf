locals {
  logging_facility_name_map = {
    "pltfm-config" = "pltfm_config"
  }

  logging_severity_level_map = {
    0 = "emergencies"
    1 = "alerts"
    2 = "critical"
    3 = "errors"
    4 = "warnings"
    5 = "notifications"
    6 = "information"
    7 = "debugging"
  }

  # 'logging level ip sla sender|responder|twamp-server' is stored as a logging facility
  logging_sla_facilities_map = { for device in local.devices : device.name => merge(
    try(local.device_config[device.name].ip_sla.logging_level_sender, null) == null ? {} : { "sla_sender" = { level = local.logging_severity_level_map[try(local.device_config[device.name].ip_sla.logging_level_sender)] } },
    try(local.device_config[device.name].ip_sla.logging_level_responder, null) == null ? {} : { "sla_responder" = { level = local.logging_severity_level_map[try(local.device_config[device.name].ip_sla.logging_level_responder)] } },
    try(local.device_config[device.name].ip_sla.logging_level_twamp_server, null) == null ? {} : { "sla_twamp" = { level = local.logging_severity_level_map[try(local.device_config[device.name].ip_sla.logging_level_twamp_server)] } },
  ) }

  # 'logging level ip pim' is stored as a logging facility
  logging_pim_facilities_map = { for device in local.devices : device.name => try(local.device_config[device.name].routing.pim.logging_level, null) == null ? {} : {
    "pim" = { level = local.logging_severity_level_map[try(local.device_config[device.name].routing.pim.logging_level)] }
  } }
  logging_devices = { for device in local.devices : device.name => device.name
  if try(local.device_config[device.name].logging, null) != null || length(local.logging_sla_facilities_map[device.name]) > 0 || length(local.logging_pim_facilities_map[device.name]) > 0 }
}

resource "nxos_logging" "logging" {
  for_each = local.logging_devices
  device   = each.key

  # loggingLogLevel
  all   = try(local.device_config[each.key].logging.logging, null) == null ? null : (try(local.device_config[each.key].logging.logging) ? "enableall" : "disableall")
  level = try(local.device_config[each.key].logging.level, null)
  facilities = length(try(local.device_config[each.key].logging.facilities, [])) + length(local.logging_sla_facilities_map[each.key]) + length(local.logging_pim_facilities_map[each.key]) > 0 ? merge({ for facility in try(local.device_config[each.key].logging.facilities, []) : try(local.logging_facility_name_map[facility.name], facility.name) => {
    level = try(facility.level, null)
  } }, local.logging_sla_facilities_map[each.key], local.logging_pim_facilities_map[each.key]) : null

  # syslogFile
  file_admin_state          = try(local.device_config[each.key].logging.logfile_name, null) != null ? "enabled" : null
  file_name                 = try(local.device_config[each.key].logging.logfile_name, null)
  file_severity             = try(local.device_config[each.key].logging.logfile_severity, null)
  file_size                 = try(local.device_config[each.key].logging.logfile_size, null)
  file_persistent_threshold = try(local.device_config[each.key].logging.logfile_persistent_threshold, null)

  # syslogRemoteDest
  remote_destinations = length(try(local.device_config[each.key].logging.servers, [])) > 0 ? { for server in try(local.device_config[each.key].logging.servers, []) : server.host => {
    admin_state                = null
    severity                   = try(server.severity, null)
    port                       = try(server.port, null)
    vrf_name                   = try(server.use_vrf, null)
    forwarding_facility        = try(server.facility, null)
    transport                  = try(server.transport, null)
    trustpoint_client_identity = try(server.trustpoint_client_identity, null)
  } } : null

  # syslogSourceInterface
  source_interface_admin_state = try(local.device_config[each.key].logging.source_interface_type, null) != null ? "enabled" : null
  source_interface_name        = try(local.device_config[each.key].logging.source_interface_type, null) != null ? "${local.intf_prefix_map[try(local.device_config[each.key].logging.source_interface_type)]}${try(local.device_config[each.key].logging.source_interface_id, "")}" : null

  # syslogTimeStamp
  timestamp_format = try(local.device_config[each.key].logging.timestamp, null)

  # syslogTermMonitor
  monitor_admin_state = try(local.device_config[each.key].logging.monitor, null) != null ? (try(local.device_config[each.key].logging.monitor) ? "enabled" : "disabled") : (try(local.device_config[each.key].logging.monitor_severity, null) != null ? "enabled" : null)
  monitor_severity    = try(local.device_config[each.key].logging.monitor_severity, null)

  # syslogConsole
  console_admin_state = try(local.device_config[each.key].logging.console, null) != null ? (try(local.device_config[each.key].logging.console) ? "enabled" : "disabled") : (try(local.device_config[each.key].logging.console_severity, null) != null ? "enabled" : null)
  console_severity    = try(local.device_config[each.key].logging.console_severity, null)

  # syslogOriginid
  origin_id_type  = try(local.device_config[each.key].logging.origin_id_type, null)
  origin_id_value = try(local.device_config[each.key].logging.origin_id_value, null)

  # syslogLoggingRateLimit
  rate_limit = try(local.device_config[each.key].logging.rate_limit, null) == null ? null : (try(local.device_config[each.key].logging.rate_limit) ? "enabled" : "disabled")

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
  ]
}
