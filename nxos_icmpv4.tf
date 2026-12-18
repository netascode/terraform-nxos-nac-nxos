locals {
  icmpv4_interfaces = flatten([
    for device in local.devices : concat(
      [for int in try(local.device_config[device.name].interfaces.ethernets, []) : {
        device              = device.name
        vrf                 = try(int.vrf, "default")
        id                  = "eth${int.id}"
        ip_redirects        = try(int.ip.redirects, null)
        ip_unreachables     = try(int.ip.unreachables, null)
        ip_port_unreachable = try(int.ip.port_unreachable, null)
        is_svi_with_vpc     = false
        } if try(int.ip.redirects, null) != null ||
        try(int.ip.unreachables, null) != null ||
        try(int.ip.port_unreachable, null) != null
      ],
      flatten([for int in try(local.device_config[device.name].interfaces.ethernets, []) :
        [for sub in try(int.subinterfaces, []) : {
          device              = device.name
          vrf                 = try(sub.vrf, "default")
          id                  = "eth${int.id}.${sub.id}"
          ip_redirects        = try(sub.ip.redirects, null)
          ip_unreachables     = try(sub.ip.unreachables, null)
          ip_port_unreachable = try(sub.ip.port_unreachable, null)
          is_svi_with_vpc     = false
          } if try(sub.ip.redirects, null) != null ||
          try(sub.ip.unreachables, null) != null ||
          try(sub.ip.port_unreachable, null) != null
        ]
      ]),
      [for int in try(local.device_config[device.name].interfaces.loopbacks, []) : {
        device              = device.name
        vrf                 = try(int.vrf, "default")
        id                  = "lo${int.id}"
        ip_redirects        = try(int.ip.redirects, null)
        ip_unreachables     = try(int.ip.unreachables, null)
        ip_port_unreachable = try(int.ip.port_unreachable, null)
        is_svi_with_vpc     = false
        } if try(int.ip.redirects, null) != null ||
        try(int.ip.unreachables, null) != null ||
        try(int.ip.port_unreachable, null) != null
      ],
      [for int in try(local.device_config[device.name].interfaces.vlans, []) : {
        device              = device.name
        vrf                 = try(int.vrf, "default")
        id                  = "vlan${int.id}"
        ip_redirects        = try(int.ip.redirects, null)
        ip_unreachables     = try(int.ip.unreachables, null)
        ip_port_unreachable = try(int.ip.port_unreachable, null)
        is_svi_with_vpc     = try(local.device_config[device.name].vpc.domain_id, null) != null
        } if try(int.ip.redirects, null) != null ||
        try(int.ip.unreachables, null) != null ||
        try(int.ip.port_unreachable, null) != null
      ],
      [for int in try(local.device_config[device.name].interfaces.port_channels, []) : {
        device              = device.name
        vrf                 = try(int.vrf, "default")
        id                  = "po${int.id}"
        ip_redirects        = try(int.ip.redirects, null)
        ip_unreachables     = try(int.ip.unreachables, null)
        ip_port_unreachable = try(int.ip.port_unreachable, null)
        is_svi_with_vpc     = false
        } if try(int.ip.redirects, null) != null ||
        try(int.ip.unreachables, null) != null ||
        try(int.ip.port_unreachable, null) != null
      ],
      flatten([for int in try(local.device_config[device.name].interfaces.port_channels, []) :
        [for sub in try(int.subinterfaces, []) : {
          device              = device.name
          vrf                 = try(sub.vrf, "default")
          id                  = "po${int.id}.${sub.id}"
          ip_redirects        = try(sub.ip.redirects, null)
          ip_unreachables     = try(sub.ip.unreachables, null)
          ip_port_unreachable = try(sub.ip.port_unreachable, null)
          is_svi_with_vpc     = false
          } if try(sub.ip.redirects, null) != null ||
          try(sub.ip.unreachables, null) != null ||
          try(sub.ip.port_unreachable, null) != null
        ]
      ]),
    )
  ])
  icmpv4_vrfs = { for entry in distinct([for int in local.icmpv4_interfaces : { device = int.device, vrf = int.vrf }]) :
    "${entry.device}/${entry.vrf}" => entry
  }
  icmpv4_vrfs_map = { for device in local.devices : device.name =>
    { for key, entry in local.icmpv4_vrfs : entry.vrf => {
      interfaces = length(try(local.icmpv4_interfaces_map[device.name][entry.vrf], {})) > 0 ? local.icmpv4_interfaces_map[device.name][entry.vrf] : null
    } if entry.device == device.name }
  }
  icmpv4_interfaces_by_device = { for int in local.icmpv4_interfaces : int.device => int... }
  icmpv4_interfaces_map = { for device in local.devices : device.name => {
    for vrf in distinct([for int in try(local.icmpv4_interfaces_by_device[device.name], []) : int.vrf]) : vrf =>
    { for int in try(local.icmpv4_interfaces_by_device[device.name], []) : int.id => {
      # Unset options fall back to the NX-OS defaults (redirects and port-unreachable enabled) because ctrl always sets all three
      control = join(",", sort(compact([
        try(int.ip_port_unreachable, null) != false ? "port-unreachable" : "",
        try(int.ip_redirects, null) != false && !int.is_svi_with_vpc ? "redirect" : "",
        try(int.ip_unreachables, false) == true ? "unreachable" : "",
      ])))
    } if int.vrf == vrf }
  } }
  icmpv4_devices = { for device in local.devices : device.name => device.name
  if can(local.icmpv4_interfaces_by_device[device.name]) }
}

resource "nxos_icmpv4" "icmpv4" {
  for_each             = local.icmpv4_devices
  device               = each.key
  admin_state          = null
  instance_admin_state = null
  control              = ""
  vrfs                 = length(local.icmpv4_vrfs_map[each.key]) > 0 ? local.icmpv4_vrfs_map[each.key] : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_ipv4.ipv4,
    nxos_loopback_interface.loopback_interface,
    nxos_physical_interface.physical_interface,
    nxos_port_channel_interface.port_channel_interface,
    nxos_subinterface.subinterface,
    nxos_svi_interface.svi_interface,
    nxos_vrf.vrf,
  ]
}
