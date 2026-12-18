locals {
  feature_devices = { for device in local.devices : device.name => device.name
    if try(local.device_config[device.name].feature, null) != null ||
  try(local.device_config[device.name].feature_set, null) != null }
}

resource "nxos_feature" "feature" {
  for_each                                 = local.feature_devices
  device                                   = each.key
  analytics                                = try(local.device_config[each.key].feature.analytics, null) == null ? null : (try(local.device_config[each.key].feature.analytics) ? "enabled" : "disabled")
  bash_shell                               = try(local.device_config[each.key].feature.bash_shell, null) == null ? null : (try(local.device_config[each.key].feature.bash_shell) ? "enabled" : "disabled")
  bfd                                      = try(local.device_config[each.key].feature.bfd, null) == null ? null : (try(local.device_config[each.key].feature.bfd) ? "enabled" : "disabled")
  bgp                                      = try(local.device_config[each.key].feature.bgp, null) == null ? null : (try(local.device_config[each.key].feature.bgp) ? "enabled" : "disabled")
  dhcp                                     = try(local.device_config[each.key].feature.dhcp, null) == null ? null : (try(local.device_config[each.key].feature.dhcp) ? "enabled" : "disabled")
  dot1x                                    = try(local.device_config[each.key].feature.dot1x, null) == null ? null : (try(local.device_config[each.key].feature.dot1x) ? "enabled" : "disabled")
  eigrp                                    = try(local.device_config[each.key].feature.eigrp, null) == null ? null : (try(local.device_config[each.key].feature.eigrp) ? "enabled" : "disabled")
  epbr                                     = try(local.device_config[each.key].feature.epbr, null) == null ? null : (try(local.device_config[each.key].feature.epbr) ? "enabled" : "disabled")
  evmed                                    = try(local.device_config[each.key].feature.evmed, null) == null ? null : (try(local.device_config[each.key].feature.evmed) ? "enabled" : "disabled")
  evpn                                     = try(local.device_config[each.key].feature.evpn, null) == null ? null : (try(local.device_config[each.key].feature.evpn) ? "enabled" : "disabled")
  grpc                                     = try(local.device_config[each.key].feature.grpc, null) == null ? null : (try(local.device_config[each.key].feature.grpc) ? "enabled" : "disabled")
  hmm                                      = try(local.device_config[each.key].feature.fabric_forwarding, null) == null ? null : (try(local.device_config[each.key].feature.fabric_forwarding) ? "enabled" : "disabled")
  hsrp                                     = try(local.device_config[each.key].feature.hsrp, null) == null ? null : (try(local.device_config[each.key].feature.hsrp) ? "enabled" : "disabled")
  interface_vlan                           = try(local.device_config[each.key].feature.interface_vlan, null) == null ? null : (try(local.device_config[each.key].feature.interface_vlan) ? "enabled" : "disabled")
  isis                                     = try(local.device_config[each.key].feature.isis, null) == null ? null : (try(local.device_config[each.key].feature.isis) ? "enabled" : "disabled")
  lacp                                     = try(local.device_config[each.key].feature.lacp, null) == null ? null : (try(local.device_config[each.key].feature.lacp) ? "enabled" : "disabled")
  lldp                                     = try(local.device_config[each.key].feature.lldp, null) == null ? null : (try(local.device_config[each.key].feature.lldp) ? "enabled" : "disabled")
  macsec                                   = try(local.device_config[each.key].feature.macsec, null) == null ? null : (try(local.device_config[each.key].feature.macsec) ? "enabled" : "disabled")
  mpls_l3vpn                               = try(local.device_config[each.key].feature.mpls_l3vpn, null) == null ? null : (try(local.device_config[each.key].feature.mpls_l3vpn) ? "enabled" : "disabled")
  mpls_segment_routing                     = try(local.device_config[each.key].feature.mpls_segment_routing, null) == null ? null : (try(local.device_config[each.key].feature.mpls_segment_routing) ? "enabled" : "disabled")
  mpls_segment_routing_traffic_engineering = try(local.device_config[each.key].feature.mpls_segment_routing_traffic_engineering, null) == null ? null : (try(local.device_config[each.key].feature.mpls_segment_routing_traffic_engineering) ? "enabled" : "disabled")
  msdp                                     = try(local.device_config[each.key].feature.msdp, null) == null ? null : (try(local.device_config[each.key].feature.msdp) ? "enabled" : "disabled")
  nat                                      = try(local.device_config[each.key].feature.nat, null) == null ? null : (try(local.device_config[each.key].feature.nat) ? "enabled" : "disabled")
  netconf                                  = try(local.device_config[each.key].feature.netconf, null) == null ? null : (try(local.device_config[each.key].feature.netconf) ? "enabled" : "disabled")
  netflow                                  = try(local.device_config[each.key].feature.netflow, null) == null ? null : (try(local.device_config[each.key].feature.netflow) ? "enabled" : "disabled")
  ngmvpn                                   = try(local.device_config[each.key].feature.ngmvpn, null) == null ? null : (try(local.device_config[each.key].feature.ngmvpn) ? "enabled" : "disabled")
  ngoam                                    = try(local.device_config[each.key].feature.ngoam, null) == null ? null : (try(local.device_config[each.key].feature.ngoam) ? "enabled" : "disabled")
  nv_overlay                               = try(local.device_config[each.key].feature.nv_overlay, null) == null ? null : (try(local.device_config[each.key].feature.nv_overlay) ? "enabled" : "disabled")
  nxapi                                    = try(local.device_config[each.key].feature.nxapi, null) == null ? null : (try(local.device_config[each.key].feature.nxapi) ? "enabled" : "disabled")
  openconfig                               = try(local.device_config[each.key].feature.openconfig, null) == null ? null : (try(local.device_config[each.key].feature.openconfig) ? "enabled" : "disabled")
  ospf                                     = try(local.device_config[each.key].feature.ospf, null) == null ? null : (try(local.device_config[each.key].feature.ospf) ? "enabled" : "disabled")
  ospfv3                                   = try(local.device_config[each.key].feature.ospfv3, null) == null ? null : (try(local.device_config[each.key].feature.ospfv3) ? "enabled" : "disabled")
  pbr                                      = try(local.device_config[each.key].feature.pbr, null) == null ? null : (try(local.device_config[each.key].feature.pbr) ? "enabled" : "disabled")
  pim                                      = try(local.device_config[each.key].feature.pim, null) == null ? null : (try(local.device_config[each.key].feature.pim) ? "enabled" : "disabled")
  poe                                      = try(local.device_config[each.key].feature.poe, null) == null ? null : (try(local.device_config[each.key].feature.poe) ? "enabled" : "disabled")
  port_security                            = try(local.device_config[each.key].feature.port_security, null) == null ? null : (try(local.device_config[each.key].feature.port_security) ? "enabled" : "disabled")
  ptp                                      = try(local.device_config[each.key].feature.ptp, null) == null ? null : (try(local.device_config[each.key].feature.ptp) ? "enabled" : "disabled")
  pvlan                                    = try(local.device_config[each.key].feature.private_vlan, null) == null ? null : (try(local.device_config[each.key].feature.private_vlan) ? "enabled" : "disabled")
  restconf                                 = try(local.device_config[each.key].feature.restconf, null) == null ? null : (try(local.device_config[each.key].feature.restconf) ? "enabled" : "disabled")
  scheduler                                = try(local.device_config[each.key].feature.scheduler, null) == null ? null : (try(local.device_config[each.key].feature.scheduler) ? "enabled" : "disabled")
  scp_server                               = try(local.device_config[each.key].feature.scp_server, null) == null ? null : (try(local.device_config[each.key].feature.scp_server) ? "enabled" : "disabled")
  security_group                           = try(local.device_config[each.key].feature.security_group, null) == null ? null : (try(local.device_config[each.key].feature.security_group) ? "enabled" : "disabled")
  sflow                                    = try(local.device_config[each.key].feature.sflow, null) == null ? null : (try(local.device_config[each.key].feature.sflow) ? "enabled" : "disabled")
  service_acceleration                     = try(local.device_config[each.key].feature.service_acceleration, null) == null ? null : (try(local.device_config[each.key].feature.service_acceleration) ? "enabled" : "disabled")
  sftp_server                              = try(local.device_config[each.key].feature.sftp_server, null) == null ? null : (try(local.device_config[each.key].feature.sftp_server) ? "enabled" : "disabled")
  sla_responder                            = try(local.device_config[each.key].feature.sla_responder, null) == null ? null : (try(local.device_config[each.key].feature.sla_responder) ? "enabled" : "disabled")
  sla_sender                               = try(local.device_config[each.key].feature.sla_sender, null) == null ? null : (try(local.device_config[each.key].feature.sla_sender) ? "enabled" : "disabled")
  sla_twamp_server                         = try(local.device_config[each.key].feature.sla_twamp_server, null) == null ? null : (try(local.device_config[each.key].feature.sla_twamp_server) ? "enabled" : "disabled")
  srv6                                     = try(local.device_config[each.key].feature.srv6, null) == null ? null : (try(local.device_config[each.key].feature.srv6) ? "enabled" : "disabled")
  ssh                                      = try(local.device_config[each.key].feature.ssh, null) == null ? null : (try(local.device_config[each.key].feature.ssh) ? "enabled" : "disabled")
  tacacs                                   = try(local.device_config[each.key].feature.tacacs, null) == null ? null : (try(local.device_config[each.key].feature.tacacs) ? "enabled" : "disabled")
  telemetry                                = try(local.device_config[each.key].feature.telemetry, null) == null ? null : (try(local.device_config[each.key].feature.telemetry) ? "enabled" : "disabled")
  telnet                                   = try(local.device_config[each.key].feature.telnet, null) == null ? null : (try(local.device_config[each.key].feature.telnet) ? "enabled" : "disabled")
  tunnel                                   = try(local.device_config[each.key].feature.tunnel, null) == null ? null : (try(local.device_config[each.key].feature.tunnel) ? "enabled" : "disabled")
  udld                                     = try(local.device_config[each.key].feature.udld, null) == null ? null : (try(local.device_config[each.key].feature.udld) ? "enabled" : "disabled")
  vn_segment                               = try(local.device_config[each.key].feature.vn_segment_vlan_based, null) == null ? null : (try(local.device_config[each.key].feature.vn_segment_vlan_based) ? "enabled" : "disabled")
  vpc                                      = try(local.device_config[each.key].feature.vpc, null) == null ? null : (try(local.device_config[each.key].feature.vpc) ? "enabled" : "disabled")
  vrrp                                     = try(local.device_config[each.key].feature.vrrp, null) == null ? null : (try(local.device_config[each.key].feature.vrrp) ? "enabled" : "disabled")
  vrrpv3                                   = try(local.device_config[each.key].feature.vrrpv3, null) == null ? null : (try(local.device_config[each.key].feature.vrrpv3) ? "enabled" : "disabled")
  vtp                                      = try(local.device_config[each.key].feature.vtp, null) == null ? null : (try(local.device_config[each.key].feature.vtp) ? "enabled" : "disabled")
  feature_sets = anytrue([try(local.device_config[each.key].feature_set.fex, null) != null, try(local.device_config[each.key].feature_set.mpls, null) != null, try(local.device_config[each.key].feature_set.virtualization, null) != null]) ? merge(
    try(local.device_config[each.key].feature_set.fex, null) == null ? {} : { "fex" = { admin_state = try(local.device_config[each.key].feature_set.fex) ? "enabled" : "disabled" } },
    try(local.device_config[each.key].feature_set.mpls, null) == null ? {} : { "mpls" = { admin_state = try(local.device_config[each.key].feature_set.mpls) ? "enabled" : "disabled" } },
    try(local.device_config[each.key].feature_set.virtualization, null) == null ? {} : { "virtualization" = { admin_state = try(local.device_config[each.key].feature_set.virtualization) ? "enabled" : "disabled" } },
  ) : null

  depends_on = [
    nxos_cli.cli_pre_9,
  ]
}
