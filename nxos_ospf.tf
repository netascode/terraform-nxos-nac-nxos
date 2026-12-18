locals {
  ospf_interfaces = concat(local.interfaces_ethernets, local.interfaces_loopbacks, local.interfaces_vlans, local.interfaces_port_channels, local.interfaces_subinterfaces)

  ospf_interfaces_by_device = { for int in local.ospf_interfaces : int.device => int... }
  ospf_interfaces_map = { for device in local.devices : device.name => {
    for proc_vrf in distinct([for int in try(local.ospf_interfaces_by_device[device.name], []) : "${int.ospf_process_name}/${int.vrf}" if int.ospf_process_name != null]) :
    proc_vrf => { for int in try(local.ospf_interfaces_by_device[device.name], []) : "${int.type}${int.id}" => {
      advertise_secondaries = int.ospf_advertise_secondaries
      area                  = int.ospf_area == null ? null : can(tonumber(int.ospf_area)) ? format("%d.%d.%d.%d", floor(tonumber(int.ospf_area) / 16777216) % 256, floor(tonumber(int.ospf_area) / 65536) % 256, floor(tonumber(int.ospf_area) / 256) % 256, tonumber(int.ospf_area) % 256) : tostring(int.ospf_area)
      bfd                   = int.ospf_bfd
      cost                  = int.ospf_cost
      dead_interval         = int.ospf_dead_interval
      hello_interval        = int.ospf_hello_interval
      network_type          = int.ospf_network_type != null ? try({ "point-to-point" = "p2p", "broadcast" = "bcast" }[int.ospf_network_type], int.ospf_network_type) : null
      passive               = int.ospf_passive
      priority              = int.ospf_priority
      control = length(compact([
        int.ospf_advertise_subnet ? "advert-subnet" : "",
        int.ospf_mtu_ignore ? "mtu-ignore" : "",
        ])) > 0 ? join(",", sort(compact([
          int.ospf_advertise_subnet ? "advert-subnet" : "",
          int.ospf_mtu_ignore ? "mtu-ignore" : "",
      ]))) : null
      node_flag                          = int.ospf_node_flag
      retransmit_interval                = int.ospf_retransmit_interval
      transmit_delay                     = int.ospf_transmit_delay
      authentication_key                 = int.ospf_authentication_key
      authentication_key_id              = int.ospf_authentication_key_id
      authentication_key_secure_mode     = int.ospf_authentication_key_secure_mode
      authentication_keychain            = int.ospf_authentication_keychain
      authentication_md5_key             = int.ospf_authentication_md5_key
      authentication_md5_key_secure_mode = int.ospf_authentication_md5_key_secure_mode
      authentication_type                = int.ospf_authentication_type
    } if int.ospf_process_name == split("/", proc_vrf)[0] && int.vrf == split("/", proc_vrf)[1] }
  } }
}

resource "nxos_ospf" "ospf" {
  for_each    = { for device in local.devices : device.name => device if try(local.device_config[device.name].feature.ospf, false) }
  device      = each.key
  admin_state = null

  instances = length(try(local.device_config[each.key].routing.ospf_processes, [])) > 0 ? { for proc in try(local.device_config[each.key].routing.ospf_processes, []) : proc.name => {
    admin_state = null

    vrfs = merge(
      # Synthetic "default" VRF from process-level attributes
      {
        "default" = {
          admin_state              = try(proc.shutdown, null) == null ? null : (try(proc.shutdown) ? "disabled" : "enabled")
          bandwidth_reference      = try(proc.auto_cost_reference_bandwidth, null)
          bandwidth_reference_unit = try(proc.auto_cost_reference_bandwidth_unit, null)
          capability_vrf_lite      = try(proc.capability_vrf_lite, null)
          control = length(compact([
            try(proc.bfd, false) ? "bfd" : "",
            try(proc.passive_interface_default, false) ? "default-passive" : "",
            try(proc.name_lookup, false) ? "name-lookup" : "",
            ])) > 0 ? join(",", sort(compact([
              try(proc.bfd, false) ? "bfd" : "",
              try(proc.passive_interface_default, false) ? "default-passive" : "",
              try(proc.name_lookup, false) ? "name-lookup" : "",
          ]))) : null
          default_metric                = try(proc.default_metric, null)
          default_route_nssa_pbit_clear = try(proc.default_route_nssa_abr_pbit_clear, null)
          discard_route = length(compact([
            try(proc.discard_route_external, false) ? "ext" : "",
            try(proc.discard_route_internal, false) ? "int" : "",
            ])) > 0 ? join(",", sort(compact([
              try(proc.discard_route_external, false) ? "ext" : "",
              try(proc.discard_route_internal, false) ? "int" : "",
          ]))) : null
          distance              = try(proc.distance, null)
          down_bit_ignore       = try(proc.down_bit_ignore, null)
          log_adjacency_changes = try(proc.log_adjacency_changes, null)
          max_ecmp              = try(proc.maximum_paths, null)
          name_lookup_vrf       = try(proc.name_lookup_use_vrf, null)
          rfc1583_compatible    = try(proc.rfc1583compatibility, null)
          router_id             = try(proc.router_id, null)

          default_information_originate_always    = try(proc.default_information_originate_always, null) != null ? (try(proc.default_information_originate_always) ? "yes" : "no") : (try(proc.default_information_originate, false) ? "no" : null)
          default_information_originate_route_map = try(proc.default_information_originate_route_map, null)
          spf_throttle_initial_interval           = try(proc.timers_throttle_spf_start_time, null)
          spf_throttle_hold_interval              = try(proc.timers_throttle_spf_hold_time, null)
          spf_throttle_max_interval               = try(proc.timers_throttle_spf_max_time, null)
          lsa_throttle_start_interval             = try(proc.timers_throttle_lsa_start_time, null)
          lsa_throttle_hold_interval              = try(proc.timers_throttle_lsa_hold_time, null)
          lsa_throttle_max_interval               = try(proc.timers_throttle_lsa_max_time, null)
          lsa_arrival_interval                    = try(proc.timers_lsa_arrival, null)
          lsa_group_pacing_interval               = try(proc.timers_lsa_group_pacing, null)
          graceful_restart_control                = try(proc.graceful_restart, null) == false ? "disabled" : (try(proc.graceful_restart_planned_only, false) ? "planned-only" : (try(proc.graceful_restart, null) == true ? "complete" : null))
          graceful_restart_period                 = try(proc.graceful_restart_grace_period, null)
          graceful_restart_helper                 = try(proc.graceful_restart_helper_disable, null) == null ? null : !try(proc.graceful_restart_helper_disable)

          max_metric_await_convergence_bgp_asn = try(proc.max_metric_router_lsa.on_startup_wait_for_bgp, null)
          max_metric_control = length(compact([
            try(proc.max_metric_router_lsa.external_lsa, false) ? "external-lsa" : "",
            try(proc.max_metric_router_lsa.on_startup, false) ? "startup" : "",
            try(proc.max_metric_router_lsa.include_stub, false) ? "stub" : "",
            try(proc.max_metric_router_lsa.summary_lsa, false) ? "summary-lsa" : "",
            ])) > 0 ? join(",", sort(compact([
              try(proc.max_metric_router_lsa.external_lsa, false) ? "external-lsa" : "",
              try(proc.max_metric_router_lsa.on_startup, false) ? "startup" : "",
              try(proc.max_metric_router_lsa.include_stub, false) ? "stub" : "",
              try(proc.max_metric_router_lsa.summary_lsa, false) ? "summary-lsa" : "",
          ]))) : null
          max_metric_external_lsa     = try(proc.max_metric_router_lsa.external_lsa, false) ? try(proc.max_metric_router_lsa.external_lsa_max_metric, null) : null
          max_metric_summary_lsa      = try(proc.max_metric_router_lsa.summary_lsa, false) ? try(proc.max_metric_router_lsa.summary_lsa_max_metric, null) : null
          max_metric_startup_interval = try(proc.max_metric_router_lsa.on_startup, false) ? try(proc.max_metric_router_lsa.on_startup_timeout, null) : null

          areas = length(try(proc.areas, [])) > 0 ? { for area in try(proc.areas, []) : (can(tonumber(area.id)) ? format("%d.%d.%d.%d", floor(tonumber(area.id) / 16777216) % 256, floor(tonumber(area.id) / 65536) % 256, floor(tonumber(area.id) / 256) % 256, tonumber(area.id) % 256) : tostring(area.id)) => {
            authentication_type = try(area.authentication, null) == null ? null : { "simple" = "simple", "message-digest" = "md5" }[try(area.authentication)]
            cost                = try(area.default_cost, null)
            control = length(compact([
              try(area.nssa_no_redistribution, null) != null ? (try(area.nssa_no_redistribution, false) ? "" : "redistribute") : "",
              try(area.no_summary, null) != null ? (try(area.no_summary, false) ? "" : "summary") : "",
              try(area.nssa_translate_type7_suppress_fa, false) ? "suppress-fa" : "",
              ])) > 0 ? join(",", sort(compact([
                try(area.nssa_no_redistribution, null) != null ? (try(area.nssa_no_redistribution, false) ? "" : "redistribute") : "",
                try(area.no_summary, null) != null ? (try(area.no_summary, false) ? "" : "summary") : "",
                try(area.nssa_translate_type7_suppress_fa, false) ? "suppress-fa" : "",
            ]))) : null
            nssa_translator_role = try(area.nssa_translate_type7, null)
            segment_routing_mpls = try(area.segment_routing_mpls, null) == null ? null : (try(area.segment_routing_mpls) ? "mpls" : "unspecified")
            type                 = try(area.type, null)
            ranges = length(try(area.ranges, [])) > 0 ? { for range in try(area.ranges, []) : range.prefix => {
              control = try(range.not_advertise, null) == null ? null : (try(range.not_advertise) ? "no-advertise" : "unspecified")
              cost    = try(range.cost, null) == null ? null : tostring(range.cost)
            } } : null
          } } : null

          redistributions = length(try(proc.redistributions, [])) > 0 ? { for redist in try(proc.redistributions, []) : "${redist.protocol};${try(redist.protocol_instance, "none")};${try(redist.asn, "none")}" => {
            route_map = try(redist.route_map, null)
          } } : null

          summary_addresses = length(try(proc.summary_addresses, [])) > 0 ? { for sum in try(proc.summary_addresses, []) : sum.prefix => {
            control = try(sum.not_advertise, null) == null ? null : (try(sum.not_advertise) ? "no-advertise" : "unspecified")
            tag     = try(sum.tag, null)
          } } : null

          interfaces = length(try(local.ospf_interfaces_map[each.key]["${proc.name}/default"], {})) > 0 ? local.ospf_interfaces_map[each.key]["${proc.name}/default"] : null
        }
      },
      # Explicit non-default VRFs
      { for vrf in try(proc.vrfs, []) : vrf.vrf => {
        admin_state              = try(vrf.shutdown, null) == null ? null : (try(vrf.shutdown) ? "disabled" : "enabled")
        bandwidth_reference      = try(vrf.auto_cost_reference_bandwidth, null)
        bandwidth_reference_unit = try(vrf.auto_cost_reference_bandwidth_unit, null)
        capability_vrf_lite      = try(vrf.capability_vrf_lite, null)
        control = length(compact([
          try(vrf.bfd, false) ? "bfd" : "",
          try(vrf.passive_interface_default, false) ? "default-passive" : "",
          try(vrf.name_lookup, false) ? "name-lookup" : "",
          ])) > 0 ? join(",", sort(compact([
            try(vrf.bfd, false) ? "bfd" : "",
            try(vrf.passive_interface_default, false) ? "default-passive" : "",
            try(vrf.name_lookup, false) ? "name-lookup" : "",
        ]))) : null
        default_metric                = try(vrf.default_metric, null)
        default_route_nssa_pbit_clear = try(vrf.default_route_nssa_abr_pbit_clear, null)
        discard_route = length(compact([
          try(vrf.discard_route_external, false) ? "ext" : "",
          try(vrf.discard_route_internal, false) ? "int" : "",
          ])) > 0 ? join(",", sort(compact([
            try(vrf.discard_route_external, false) ? "ext" : "",
            try(vrf.discard_route_internal, false) ? "int" : "",
        ]))) : null
        distance              = try(vrf.distance, null)
        down_bit_ignore       = try(vrf.down_bit_ignore, null)
        log_adjacency_changes = try(vrf.log_adjacency_changes, null)
        max_ecmp              = try(vrf.maximum_paths, null)
        name_lookup_vrf       = try(vrf.name_lookup_use_vrf, null)
        rfc1583_compatible    = try(vrf.rfc1583compatibility, null)
        router_id             = try(vrf.router_id, null)

        default_information_originate_always    = try(vrf.default_information_originate_always, null) != null ? (try(vrf.default_information_originate_always) ? "yes" : "no") : (try(vrf.default_information_originate, false) ? "no" : null)
        default_information_originate_route_map = try(vrf.default_information_originate_route_map, null)
        spf_throttle_initial_interval           = try(vrf.timers_throttle_spf_start_time, null)
        spf_throttle_hold_interval              = try(vrf.timers_throttle_spf_hold_time, null)
        spf_throttle_max_interval               = try(vrf.timers_throttle_spf_max_time, null)
        lsa_throttle_start_interval             = try(vrf.timers_throttle_lsa_start_time, null)
        lsa_throttle_hold_interval              = try(vrf.timers_throttle_lsa_hold_time, null)
        lsa_throttle_max_interval               = try(vrf.timers_throttle_lsa_max_time, null)
        lsa_arrival_interval                    = try(vrf.timers_lsa_arrival, null)
        lsa_group_pacing_interval               = try(vrf.timers_lsa_group_pacing, null)
        graceful_restart_control                = try(vrf.graceful_restart, null) == false ? "disabled" : (try(vrf.graceful_restart_planned_only, false) ? "planned-only" : (try(vrf.graceful_restart, null) == true ? "complete" : null))
        graceful_restart_period                 = try(vrf.graceful_restart_grace_period, null)
        graceful_restart_helper                 = try(vrf.graceful_restart_helper_disable, null) == null ? null : !try(vrf.graceful_restart_helper_disable)

        max_metric_await_convergence_bgp_asn = try(vrf.max_metric_router_lsa.on_startup_wait_for_bgp, null)
        max_metric_control = length(compact([
          try(vrf.max_metric_router_lsa.external_lsa, false) ? "external-lsa" : "",
          try(vrf.max_metric_router_lsa.on_startup, false) ? "startup" : "",
          try(vrf.max_metric_router_lsa.include_stub, false) ? "stub" : "",
          try(vrf.max_metric_router_lsa.summary_lsa, false) ? "summary-lsa" : "",
          ])) > 0 ? join(",", sort(compact([
            try(vrf.max_metric_router_lsa.external_lsa, false) ? "external-lsa" : "",
            try(vrf.max_metric_router_lsa.on_startup, false) ? "startup" : "",
            try(vrf.max_metric_router_lsa.include_stub, false) ? "stub" : "",
            try(vrf.max_metric_router_lsa.summary_lsa, false) ? "summary-lsa" : "",
        ]))) : null
        max_metric_external_lsa     = try(vrf.max_metric_router_lsa.external_lsa, false) ? try(vrf.max_metric_router_lsa.external_lsa_max_metric, null) : null
        max_metric_summary_lsa      = try(vrf.max_metric_router_lsa.summary_lsa, false) ? try(vrf.max_metric_router_lsa.summary_lsa_max_metric, null) : null
        max_metric_startup_interval = try(vrf.max_metric_router_lsa.on_startup, false) ? try(vrf.max_metric_router_lsa.on_startup_timeout, null) : null

        areas = length(try(vrf.areas, [])) > 0 ? { for area in try(vrf.areas, []) : (can(tonumber(area.id)) ? format("%d.%d.%d.%d", floor(tonumber(area.id) / 16777216) % 256, floor(tonumber(area.id) / 65536) % 256, floor(tonumber(area.id) / 256) % 256, tonumber(area.id) % 256) : tostring(area.id)) => {
          authentication_type = try(area.authentication, null) == null ? null : { "simple" = "simple", "message-digest" = "md5" }[try(area.authentication)]
          cost                = try(area.default_cost, null)
          control = length(compact([
            try(area.nssa_no_redistribution, null) != null ? (try(area.nssa_no_redistribution, false) ? "" : "redistribute") : "",
            try(area.no_summary, null) != null ? (try(area.no_summary, false) ? "" : "summary") : "",
            try(area.nssa_translate_type7_suppress_fa, false) ? "suppress-fa" : "",
            ])) > 0 ? join(",", sort(compact([
              try(area.nssa_no_redistribution, null) != null ? (try(area.nssa_no_redistribution, false) ? "" : "redistribute") : "",
              try(area.no_summary, null) != null ? (try(area.no_summary, false) ? "" : "summary") : "",
              try(area.nssa_translate_type7_suppress_fa, false) ? "suppress-fa" : "",
          ]))) : null
          nssa_translator_role = try(area.nssa_translate_type7, null)
          segment_routing_mpls = try(area.segment_routing_mpls, null) == null ? null : (try(area.segment_routing_mpls) ? "mpls" : "unspecified")
          type                 = try(area.type, null)
          ranges = length(try(area.ranges, [])) > 0 ? { for range in try(area.ranges, []) : range.prefix => {
            control = try(range.not_advertise, null) == null ? null : (try(range.not_advertise) ? "no-advertise" : "unspecified")
            cost    = try(range.cost, null) == null ? null : tostring(range.cost)
          } } : null
        } } : null

        redistributions = length(try(vrf.redistributions, [])) > 0 ? { for redist in try(vrf.redistributions, []) : "${redist.protocol};${try(redist.protocol_instance, "none")};${try(redist.asn, "none")}" => {
          route_map = try(redist.route_map, null)
        } } : null

        summary_addresses = length(try(vrf.summary_addresses, [])) > 0 ? { for sum in try(vrf.summary_addresses, []) : sum.prefix => {
          control = try(sum.not_advertise, null) == null ? null : (try(sum.not_advertise) ? "no-advertise" : "unspecified")
          tag     = try(sum.tag, null)
        } } : null

        interfaces = length(try(local.ospf_interfaces_map[each.key]["${proc.name}/${vrf.vrf}"], {})) > 0 ? local.ospf_interfaces_map[each.key]["${proc.name}/${vrf.vrf}"] : null
      } }
    )
  } } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_keychain.keychain,
    nxos_loopback_interface.loopback_interface,
    nxos_physical_interface.physical_interface,
    nxos_port_channel_interface.port_channel_interface,
    nxos_route_policy.route_policy,
    nxos_subinterface.subinterface,
    nxos_svi_interface.svi_interface,
    nxos_vrf.vrf,
  ]
}
