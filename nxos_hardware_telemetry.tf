locals {
  netflow_dn = "sys/hwtelemetry/netflow/inst-netflow"

  # Flow monitor attachments per device: one entry per interface, protocol and direction.
  # The DME keys them by interface index: eth<slot>/<port> = 0x1a000000 + (slot-1)<<19 + (port-1)<<9,
  # po<id> = 0x16000000 + id - 1, vlan<id> = 0x9010000 + id. Breakout ports and subinterfaces are not supported.
  netflow_interface_monitors = { for device in local.devices : device.name => flatten([
    for intf in concat(
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        ifindex = 436207616 + (tonumber(split("/", int.id)[0]) - 1) * 524288 + (tonumber(split("/", int.id)[1]) - 1) * 512
        config  = int
      } if length(split("/", int.id)) == 2],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        ifindex = 369098752 + tonumber(int.id) - 1
        config  = int
      }],
      [for int in try(local.device_config[device.name].interfaces.vlans, []) : {
        ifindex = 151060480 + tonumber(int.id)
        config  = int
      }],
      ) : [
      for attachment in [
        { monitor = try(intf.config.ip.flow_monitor_input, null), protocol = "ipv4", direction = "in" },
        { monitor = try(intf.config.ip.flow_monitor_output, null), protocol = "ipv4", direction = "out" },
        { monitor = try(intf.config.ipv6.flow_monitor_input, null), protocol = "ipv6", direction = "in" },
        { monitor = try(intf.config.ipv6.flow_monitor_output, null), protocol = "ipv6", direction = "out" },
        { monitor = try(intf.config.layer2_switched_flow_monitor_input, null), protocol = "ce", direction = "in" },
        ] : {
        ifindex   = tostring(intf.ifindex)
        tdn       = "${local.netflow_dn}/monitor-[${attachment.monitor}]"
        protocol  = attachment.protocol
        direction = attachment.direction
      } if attachment.monitor != null
    ]
  ]) }

  # Ordered like the DME bitmask values
  netflow_record_collect_values = [
    { attr = "collect_counter_bytes", value = "count-bytes" },
    { attr = "collect_counter_packets", value = "count-pkts" },
    { attr = "collect_timestamp_sys_uptime_first", value = "ts-first" },
    { attr = "collect_timestamp_sys_uptime_last", value = "ts-recent" },
    { attr = "collect_transport_tcp_flags", value = "tcp-flags" },
    { attr = "collect_ip_version", value = "ip-version" },
    { attr = "collect_counter_bytes_long", value = "count-bytes-long" },
    { attr = "collect_counter_packets_long", value = "count-pkts-long" },
  ]

  netflow_record_match_values = [
    { attr = "match_datalink_ethertype", value = "ethertype" },
    { attr = "match_datalink_mac_destination_address", value = "dst-mac" },
    { attr = "match_datalink_mac_source_address", value = "src-mac" },
    { attr = "match_datalink_vlan", value = "vlan" },
    { attr = "match_ip_protocol", value = "proto" },
    { attr = "match_ip_tos", value = "tos" },
    { attr = "match_ipv4_source_address", value = "src-ipv4" },
    { attr = "match_ipv4_destination_address", value = "dst-ipv4" },
    { attr = "match_ipv6_source_address", value = "src-ipv6" },
    { attr = "match_ipv6_destination_address", value = "dst-ipv6" },
    { attr = "match_transport_source_port", value = "src-port" },
    { attr = "match_transport_destination_port", value = "dst-port" },
    { attr = "match_ipv6_options", value = "opt-ipv6" },
    { attr = "match_ipv6_flow_label", value = "flow-lbl-ipv6" },
  ]
  hardware_telemetry_devices = { for device in local.devices : device.name => device.name
    if try(local.device_config[device.name].sflow, null) != null ||
    try(local.device_config[device.name].netflow, null) != null ||
  length(local.netflow_interface_monitors[device.name]) > 0 }
}

resource "nxos_hardware_telemetry" "hardware_telemetry" {
  for_each                         = local.hardware_telemetry_devices
  device                           = each.key
  sflow_agent_address              = try(local.device_config[each.key].sflow.agent_ip, null)
  sflow_counter_poll_interval      = try(local.device_config[each.key].sflow.counter_poll_interval, null)
  sflow_extended_bgp               = try(local.device_config[each.key].sflow.extended_bgp, null)
  sflow_extended_switch            = try(local.device_config[each.key].sflow.extended_switch, null)
  sflow_max_header_size            = try(local.device_config[each.key].sflow.max_sampled_size, null)
  sflow_packet_sampling_rate       = try(local.device_config[each.key].sflow.sampling_rate, null)
  sflow_receiver_max_datagram_size = try(local.device_config[each.key].sflow.max_datagram_size, null)
  sflow_receiver_port              = try(local.device_config[each.key].sflow.collector_port, null)
  receivers = try({ for collector in local.device_config[each.key].sflow.collectors :
    "${try(collector.vrf, "default")};${collector.address}" => {
      source_address = try(collector.source_address, null)
    }
  }, null)
  data_sources = length(try(local.device_config[each.key].sflow.data_source_interfaces, [])) > 0 ? { for ds in try(local.device_config[each.key].sflow.data_source_interfaces, []) :
    "${local.intf_prefix_map[ds.interface_type]}${ds.interface_id}" => {}
  } : null

  netflow_rtp_ipv4     = try(local.device_config[each.key].netflow.ip_flow_rtp, null) != null ? try(local.device_config[each.key].netflow.ip_flow_rtp) : try(local.device_config[each.key].netflow.ip_flow_rtp_acl, null) != null ? true : null
  netflow_rtp_ipv4_acl = try(local.device_config[each.key].netflow.ip_flow_rtp_acl, null)
  netflow_rtp_ipv6     = try(local.device_config[each.key].netflow.ipv6_flow_rtp, null) != null ? try(local.device_config[each.key].netflow.ipv6_flow_rtp) : try(local.device_config[each.key].netflow.ipv6_flow_rtp_acl, null) != null ? true : null
  netflow_rtp_ipv6_acl = try(local.device_config[each.key].netflow.ipv6_flow_rtp_acl, null)
  netflow_rtp_history  = try(local.device_config[each.key].netflow.flow_rtp_history, null)
  netflow_rtp_timeout  = try(local.device_config[each.key].netflow.flow_rtp_timeout, null)
  netflow_instances = anytrue([
    try(local.device_config[each.key].netflow.flow_timeout, null) != null,
    length(try(local.device_config[each.key].netflow.records, [])) > 0,
    length(try(local.device_config[each.key].netflow.exporters, [])) > 0,
    length(try(local.device_config[each.key].netflow.monitors, [])) > 0,
    length(local.netflow_interface_monitors[each.key]) > 0,
    ]) ? {
    "netflow" = {
      timeout = try(local.device_config[each.key].netflow.flow_timeout, null)
      records = length(try(local.device_config[each.key].netflow.records, [])) > 0 ? { for record in try(local.device_config[each.key].netflow.records, []) : record.name => {
        description = try(record.description, null)
        collect     = length([for flag in local.netflow_record_collect_values : flag.value if try(record[flag.attr], false)]) > 0 ? join(",", [for flag in local.netflow_record_collect_values : flag.value if try(record[flag.attr], false)]) : null
        match       = length([for flag in local.netflow_record_match_values : flag.value if try(record[flag.attr], false)]) > 0 ? join(",", [for flag in local.netflow_record_match_values : flag.value if try(record[flag.attr], false)]) : null
      } } : null
      exporters = length(try(local.device_config[each.key].netflow.exporters, [])) > 0 ? { for exporter in try(local.device_config[each.key].netflow.exporters, []) : exporter.name => {
        description             = try(exporter.description, null)
        destination_address     = try(exporter.destination, null)
        destination_port        = try(exporter.transport_udp, null)
        dscp                    = try(exporter.dscp, null)
        exporter_stats_timeout  = try(exporter.option_exporter_stats_timeout, null)
        interface_table_timeout = try(exporter.option_interface_table_timeout, null)
        source_interface        = try(exporter.source_interface_type, null) != null ? "${local.intf_prefix_map[try(exporter.source_interface_type)]}${try(exporter.source_interface_id, "")}" : null
        template_data_timeout   = try(exporter.template_data_timeout, null)
        version                 = try(exporter.version, null)
        vrf_name                = try(exporter.vrf, null)
      } } : null
      monitors = length(try(local.device_config[each.key].netflow.monitors, [])) > 0 ? { for monitor in try(local.device_config[each.key].netflow.monitors, []) : monitor.name => {
        description      = try(monitor.description, null)
        record_target_dn = try(monitor.record, null) != null ? "${local.netflow_dn}/recordp-[${monitor.record}]" : null
        # The CLI "exporter" lines of a monitor are modelled as one collector bucket
        collector_buckets = length(try(monitor.exporters, [])) > 0 ? {
          "1" = {
            exporters = { for exporter in monitor.exporters : "${local.netflow_dn}/collector-[${exporter}]" => {} }
          }
        } : null
      } } : null
      forward_instance_targets = length(local.netflow_interface_monitors[each.key]) > 0 ? { for ifindex in distinct([for m in local.netflow_interface_monitors[each.key] : m.ifindex]) : ifindex => {
        monitors = { for tdn, attachments in { for m in local.netflow_interface_monitors[each.key] : m.tdn => m... if m.ifindex == ifindex } : tdn => {
          protocol       = attachments[0].protocol
          flow_direction = length(distinct([for a in attachments : a.direction])) > 1 ? "both" : attachments[0].direction
        } }
      } } : null
    }
  } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_vrf.vrf,
    nxos_access_list.access_list,
    nxos_physical_interface.physical_interface,
    nxos_port_channel_interface.port_channel_interface,
    nxos_svi_interface.svi_interface,
  ]
}
