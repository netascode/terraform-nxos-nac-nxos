locals {
  user_command_type_map = {
    "config-commands" = "config"
    "commands"        = "exec"
  }

  crypto_key_type_map = {
    "rsa" = "Type_RSA"
    "ecc" = "Type_ECC"
  }
  user_management_devices = { for device in local.devices : device.name => device.name
    if try(local.device_config[device.name].aaa.users, null) != null ||
    try(local.device_config[device.name].banner, null) != null ||
    try(local.device_config[device.name].system.login_block_for, null) != null ||
    try(local.device_config[device.name].system.login_block_for_attempts, null) != null ||
    try(local.device_config[device.name].system.login_block_for_within, null) != null ||
    try(local.device_config[device.name].system.login_quiet_mode_access_class, null) != null ||
    try(local.device_config[device.name].aaa.radius, null) != null ||
    try(local.device_config[device.name].aaa.tacacs, null) != null ||
    try(local.device_config[device.name].aaa.authentication, null) != null ||
    length(try(local.device_config[device.name].aaa.authorization, [])) > 0 ||
    try(local.device_config[device.name].aaa.accounting, null) != null ||
    length(try(local.device_config[device.name].crypto.keys, [])) > 0 ||
  length(try(local.device_config[device.name].crypto.ca_trustpoints, [])) > 0 }
}

resource "nxos_user_management" "user_management" {
  for_each = local.user_management_devices
  device   = each.key

  # Top-level attributes (aaaUserEp) — data model path: users
  alphabet_sequence         = try(local.device_config[each.key].aaa.users.userpassphrase.sequence_alphabet_length, null)
  keyboard_sequence         = try(local.device_config[each.key].aaa.users.userpassphrase.sequence_keyboard_length, null)
  max_logins                = try(local.device_config[each.key].aaa.users.max_logins, null)
  min_unique                = try(local.device_config[each.key].aaa.users.userpassphrase.min_unique, null)
  password_grace_time       = try(local.device_config[each.key].aaa.users.userpassphrase.default_gracetime, null)
  password_life_time        = try(local.device_config[each.key].aaa.users.userpassphrase.default_lifetime, null)
  password_max_length       = try(local.device_config[each.key].aaa.users.userpassphrase.max_length, null)
  password_min_length       = try(local.device_config[each.key].aaa.users.userpassphrase.min_length, null)
  password_strength_check   = try(local.device_config[each.key].aaa.users.password_strength_check, null) == null ? null : (try(local.device_config[each.key].aaa.users.password_strength_check) ? "yes" : "no")
  password_warning_time     = try(local.device_config[each.key].aaa.users.userpassphrase.default_warntime, null)
  service_password_recovery = try(local.device_config[each.key].aaa.users.service_password_recovery, null) == null ? null : (try(local.device_config[each.key].aaa.users.service_password_recovery) ? "yes" : "no")

  # Pre-login banner (aaaPreLoginBanner) — data model path: banner.motd
  pre_login_banner_message = try(local.device_config[each.key].banner.motd, null)

  # Post-login banner (aaaPostLoginBanner) — data model path: banner.exec
  post_login_banner_message = try(local.device_config[each.key].banner.exec, null)

  # Login protection (aaaLoginProtection) — data model path: system.login_*
  login_block_time      = try(local.device_config[each.key].system.login_block_for, null)
  login_attempts        = try(local.device_config[each.key].system.login_block_for_attempts, null)
  login_attempts_window = try(local.device_config[each.key].system.login_block_for_within, null)
  login_access_list     = try(local.device_config[each.key].system.login_quiet_mode_access_class, null)

  # Users (aaaUser) — data model path: users.accounts
  users = length(try(local.device_config[each.key].aaa.users.accounts, [])) > 0 ? { for user in try(local.device_config[each.key].aaa.users.accounts, []) : user.username => {
    expiration               = try(user.expiration, null)
    expires                  = try(user.expires, null) == null ? null : (try(user.expires) ? "yes" : "no")
    password                 = try(user.password, null)
    password_encryption_type = try(user.password_encryption_type, null)
    shell_type               = try(user.shelltype, null) == null ? null : (try(user.shelltype) == "bash" ? "shellbash" : "shellvsh")
    ssh_key                  = try(user.sshkey, null)

    # User roles (aaaUserRole via aaaUserDomain) — data model path: users.accounts.roles
    roles = length(try(user.roles, [])) > 0 ? { for role in try(user.roles, []) : role.name => {
    } } : null
  } } : null

  # Role feature groups (aaaRoleFeatureGroup) — data model path: aaa.role_feature_groups
  role_feature_groups = length(try(local.device_config[each.key].aaa.role_feature_groups, [])) > 0 ? { for group in try(local.device_config[each.key].aaa.role_feature_groups, []) : group.name => {
    # Features (aaaFeatureName) — data model path: aaa.role_feature_groups.features
    features = length(try(group.features, [])) > 0 ? { for feature in try(group.features, []) : feature => {
    } } : null
  } } : null

  # Roles (aaaRole) — data model path: aaa.roles
  roles = length(try(local.device_config[each.key].aaa.roles, [])) > 0 ? { for role in try(local.device_config[each.key].aaa.roles, []) : role.name => {
    description    = try(role.description, null)
    deny_interface = try(role.interface_policy.deny, null) == null ? null : (try(role.interface_policy.deny) ? "yes" : "no")
    deny_vlan      = try(role.vlan_policy.deny, null) == null ? null : (try(role.vlan_policy.deny) ? "yes" : "no")
    deny_vrf       = try(role.vrf_policy.deny, null) == null ? null : (try(role.vrf_policy.deny) ? "yes" : "no")

    # Role rules (aaaRoleRule) — data model path: aaa.roles.rules
    rules = length(try(role.rules, [])) > 0 ? { for rule in try(role.rules, []) : rule.number => {
      permission = try(rule.action, null)
      access     = try(rule.command, null) != null ? "command" : try(rule.permission, null)
      command    = try(rule.command, null)
      scope      = try(rule.feature, null) != null ? "feature" : try(rule.feature_group, null) != null ? "feature-group" : try(rule.oid, null) != null ? "oid" : null
      scope_name = try(rule.feature, null) != null ? rule.feature : try(rule.feature_group, null) != null ? rule.feature_group : try(rule.oid, null)
    } } : null

    # Permitted VLANs (aaaPermitVlan) — data model path: aaa.roles.vlan_policy.permit_vlans, one object per VLAN
    permitted_vlans = length(try(role.vlan_policy.permit_vlans.ids, [])) > 0 || length(try(role.vlan_policy.permit_vlans.ranges, [])) > 0 ? { for vlan in distinct(concat(
      try(role.vlan_policy.permit_vlans.ids, []),
      flatten([for range in try(role.vlan_policy.permit_vlans.ranges, []) : range(range.from, range.to + 1)]),
    )) : "vlan-${vlan}" => {} } : null

    # Permitted interfaces (aaaPermitIntf) — data model path: aaa.roles.interface_policy.permit_interfaces
    permitted_interfaces = length(try(role.interface_policy.permit_interfaces, [])) > 0 ? { for intf in try(role.interface_policy.permit_interfaces, []) : "${local.intf_prefix_map[intf.interface_type]}${intf.interface_id}" => {
    } } : null

    # Permitted VRFs (aaaPermitVrf) — data model path: aaa.roles.vrf_policy.permit_vrfs
    permitted_vrfs = length(try(role.vrf_policy.permit_vrfs, [])) > 0 ? { for vrf in try(role.vrf_policy.permit_vrfs, []) : vrf => {
    } } : null
  } } : null

  # TACACS+ (aaaTacacsPlusEp) — data model path: tacacs
  tacacs_deadtime         = try(local.device_config[each.key].aaa.tacacs.deadtime, null)
  tacacs_key              = try(local.device_config[each.key].aaa.tacacs.key, null)
  tacacs_key_encryption   = try(local.device_config[each.key].aaa.tacacs.key_encryption, null)
  tacacs_retries          = try(local.device_config[each.key].aaa.tacacs.retries, null)
  tacacs_source_interface = try(local.device_config[each.key].aaa.tacacs.source_interface_type, null) != null ? "${local.intf_prefix_map[try(local.device_config[each.key].aaa.tacacs.source_interface_type)]}${try(local.device_config[each.key].aaa.tacacs.source_interface_id, "")}" : null
  tacacs_timeout          = try(local.device_config[each.key].aaa.tacacs.timeout, null)

  # TACACS+ providers (aaaTacacsPlusProvider) — data model path: tacacs.servers
  tacacs_providers = length(try(local.device_config[each.key].aaa.tacacs.servers, [])) > 0 ? { for server in try(local.device_config[each.key].aaa.tacacs.servers, []) : server.host => {
    authentication_protocol  = try(server.test_authentication_protocol, null)
    key                      = try(server.key, null)
    key_encryption           = try(server.key_encryption, null)
    monitoring_idle_time     = try(server.test_idle_time, null)
    monitoring_password      = try(server.test_password, null)
    monitoring_password_type = try(server.test_password_type, null)
    monitoring_user          = try(server.test_username, null)
    port                     = try(server.port, null)
    retries                  = try(server.retries, null)
    single_connection        = try(server.single_connection, null) == null ? null : (try(server.single_connection) ? "yes" : "no")
    timeout                  = try(server.timeout, null)
  } } : null

  # TACACS+ provider groups (aaaTacacsPlusProviderGroup) — data model path: tacacs.server_groups
  tacacs_provider_groups = length(try(local.device_config[each.key].aaa.tacacs.server_groups, [])) > 0 ? { for group in try(local.device_config[each.key].aaa.tacacs.server_groups, []) : group.name => {
    deadtime         = try(group.deadtime, null)
    source_interface = try(group.source_interface_type, null) != null ? "${local.intf_prefix_map[try(group.source_interface_type)]}${try(group.source_interface_id, "")}" : null
    vrf              = try(group.use_vrf, null)

    # TACACS+ provider group server members (aaaProviderRef) — data model path: tacacs.server_groups.servers
    servers = length(try(group.servers, [])) > 0 ? { for server in try(group.servers, []) : server.host => {
      order = try(server.order, null)
    } } : null
  } } : null

  # RADIUS (aaaRadiusEp) — data model path: aaa.radius
  radius_deadtime         = try(local.device_config[each.key].aaa.radius.deadtime, null)
  radius_key              = try(local.device_config[each.key].aaa.radius.key, null)
  radius_key_encryption   = try(local.device_config[each.key].aaa.radius.key_encryption, null)
  radius_retries          = try(local.device_config[each.key].aaa.radius.retransmit, null)
  radius_secure_mode      = try(local.device_config[each.key].aaa.radius.secure, null)
  radius_source_interface = try(local.device_config[each.key].aaa.radius.source_interface_type, null) != null ? "${local.intf_prefix_map[try(local.device_config[each.key].aaa.radius.source_interface_type)]}${try(local.device_config[each.key].aaa.radius.source_interface_id, "")}" : null
  radius_timeout          = try(local.device_config[each.key].aaa.radius.timeout, null)

  # RADIUS server monitoring (aaaRadiusServerMonitor) — data model path: aaa.radius.test_*
  radius_monitoring_idle_time     = try(local.device_config[each.key].aaa.radius.test_idle_time, null)
  radius_monitoring_password      = try(local.device_config[each.key].aaa.radius.test_password, null)
  radius_monitoring_password_type = try(local.device_config[each.key].aaa.radius.test_password_type, null)
  radius_monitoring_user          = try(local.device_config[each.key].aaa.radius.test_username, null)

  # RADIUS providers (aaaRadiusProvider) — data model path: aaa.radius.servers
  radius_providers = length(try(local.device_config[each.key].aaa.radius.servers, [])) > 0 ? { for server in try(local.device_config[each.key].aaa.radius.servers, []) : server.host => {
    accounting_port          = try(server.acct_port, null)
    authentication_port      = try(server.auth_port, null)
    dtls_client_trustpoint   = try(server.dtls_client_trustpoint, null)
    dtls_idle_timeout        = try(server.dtls_idle_timeout, null)
    key                      = try(server.key, null)
    key_encryption           = try(server.key_encryption, null)
    monitoring_idle_time     = try(server.test_idle_time, null)
    monitoring_password      = try(server.test_password, null)
    monitoring_password_type = try(server.test_password_type, null)
    monitoring_user          = try(server.test_username, null)
    retries                  = try(server.retransmit, null)
    timeout                  = try(server.timeout, null)
    tls_client_trustpoint    = try(server.tls_client_trustpoint, null)
    tls_idle_timeout         = try(server.tls_idle_timeout, null)
    # CLI "authentication" -> Auth, "accounting" -> Acc, both or neither -> All
    use_type = try(server.authentication, null) == null && try(server.accounting, null) == null ? null : (try(server.authentication, false) == try(server.accounting, false) ? "All" : (try(server.authentication, false) ? "Auth" : "Acc"))
  } } : null

  # RADIUS provider groups (aaaRadiusProviderGroup) — data model path: aaa.radius.server_groups
  radius_provider_groups = length(try(local.device_config[each.key].aaa.radius.server_groups, [])) > 0 ? { for group in try(local.device_config[each.key].aaa.radius.server_groups, []) : group.name => {
    deadtime         = try(group.deadtime, null)
    source_interface = try(group.source_interface_type, null) != null ? "${local.intf_prefix_map[try(group.source_interface_type)]}${try(group.source_interface_id, "")}" : null
    vrf              = try(group.use_vrf, null)

    # RADIUS provider group server members (aaaProviderRef) — data model path: aaa.radius.server_groups.servers
    servers = length(try(group.servers, [])) > 0 ? { for server in try(group.servers, []) : server.host => {
    } } : null
  } } : null

  # Authentication realm (aaaAuthRealm) — data model path: aaa.authentication
  authentication_realm_default_role_policy     = try(local.device_config[each.key].aaa.authentication.default_role, null)
  authentication_realm_radius_directed_request = try(local.device_config[each.key].aaa.authentication.radius_directed_request, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.radius_directed_request) ? "yes" : "no")
  authentication_realm_tacacs_directed_request = try(local.device_config[each.key].aaa.authentication.tacacs_directed_request, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.tacacs_directed_request) ? "yes" : "no")

  # Default authentication (aaaDefaultAuth) — data model path: aaa.authentication.login_default_*
  default_authentication_error_enable     = try(local.device_config[each.key].aaa.authentication.login_default_error_enable, null)
  default_authentication_fallback         = try(local.device_config[each.key].aaa.authentication.login_default_fallback, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.login_default_fallback) ? "yes" : "no")
  default_authentication_invalid_user_log = try(local.device_config[each.key].aaa.authentication.login_default_invalid_username_log, null)
  default_authentication_local            = try(local.device_config[each.key].aaa.authentication.login_default_local, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.login_default_local) ? "yes" : "no")
  default_authentication_none             = try(local.device_config[each.key].aaa.authentication.login_default_none, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.login_default_none) ? "yes" : "no")
  default_authentication_provider_group   = try(local.device_config[each.key].aaa.authentication.login_default_groups[0], null)
  default_authentication_provider_group_2 = try(local.device_config[each.key].aaa.authentication.login_default_groups[1], null)
  default_authentication_provider_group_3 = try(local.device_config[each.key].aaa.authentication.login_default_groups[2], null)
  default_authentication_provider_group_4 = try(local.device_config[each.key].aaa.authentication.login_default_groups[3], null)
  default_authentication_provider_group_5 = try(local.device_config[each.key].aaa.authentication.login_default_groups[4], null)
  default_authentication_provider_group_6 = try(local.device_config[each.key].aaa.authentication.login_default_groups[5], null)
  default_authentication_provider_group_7 = try(local.device_config[each.key].aaa.authentication.login_default_groups[6], null)
  default_authentication_provider_group_8 = try(local.device_config[each.key].aaa.authentication.login_default_groups[7], null)

  # Console authentication (aaaConsoleAuth) — data model path: aaa.authentication.login_console_*
  console_authentication_error_enable     = try(local.device_config[each.key].aaa.authentication.login_console_error_enable, null)
  console_authentication_fallback         = try(local.device_config[each.key].aaa.authentication.login_console_fallback, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.login_console_fallback) ? "yes" : "no")
  console_authentication_invalid_user_log = try(local.device_config[each.key].aaa.authentication.login_console_invalid_username_log, null)
  console_authentication_local            = try(local.device_config[each.key].aaa.authentication.login_console_local, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.login_console_local) ? "yes" : "no")
  console_authentication_none             = try(local.device_config[each.key].aaa.authentication.login_console_none, null) == null ? null : (try(local.device_config[each.key].aaa.authentication.login_console_none) ? "yes" : "no")
  console_authentication_provider_group   = try(local.device_config[each.key].aaa.authentication.login_console_groups[0], null)
  console_authentication_provider_group_2 = try(local.device_config[each.key].aaa.authentication.login_console_groups[1], null)
  console_authentication_provider_group_3 = try(local.device_config[each.key].aaa.authentication.login_console_groups[2], null)
  console_authentication_provider_group_4 = try(local.device_config[each.key].aaa.authentication.login_console_groups[3], null)
  console_authentication_provider_group_5 = try(local.device_config[each.key].aaa.authentication.login_console_groups[4], null)
  console_authentication_provider_group_6 = try(local.device_config[each.key].aaa.authentication.login_console_groups[5], null)
  console_authentication_provider_group_7 = try(local.device_config[each.key].aaa.authentication.login_console_groups[6], null)
  console_authentication_provider_group_8 = try(local.device_config[each.key].aaa.authentication.login_console_groups[7], null)

  # Default authorizations (aaaDefaultAuthor) — data model path: aaa.authorization
  default_authorizations = length(try(local.device_config[each.key].aaa.authorization, [])) > 0 ? { for authz in try(local.device_config[each.key].aaa.authorization, []) : local.user_command_type_map[authz.command_type] => {
    authorization_method_none = try(authz.none, null)
    local_rbac                = try(authz.local, null)
    provider_group            = try(authz.groups[0], null)
    provider_group_2          = try(authz.groups[1], null)
    provider_group_3          = try(authz.groups[2], null)
    provider_group_4          = try(authz.groups[3], null)
    provider_group_5          = try(authz.groups[4], null)
    provider_group_6          = try(authz.groups[5], null)
    provider_group_7          = try(authz.groups[6], null)
    provider_group_8          = try(authz.groups[7], null)
  } } : null

  # Default accounting (aaaDefaultAcc) — data model path: aaa.accounting
  default_accounting_method_none      = try(local.device_config[each.key].aaa.accounting.none, null)
  default_accounting_local_rbac       = try(local.device_config[each.key].aaa.accounting.local, null)
  default_accounting_provider_group   = try(local.device_config[each.key].aaa.accounting.groups[0], null)
  default_accounting_provider_group_2 = try(local.device_config[each.key].aaa.accounting.groups[1], null)
  default_accounting_provider_group_3 = try(local.device_config[each.key].aaa.accounting.groups[2], null)
  default_accounting_provider_group_4 = try(local.device_config[each.key].aaa.accounting.groups[3], null)
  default_accounting_provider_group_5 = try(local.device_config[each.key].aaa.accounting.groups[4], null)
  default_accounting_provider_group_6 = try(local.device_config[each.key].aaa.accounting.groups[5], null)
  default_accounting_provider_group_7 = try(local.device_config[each.key].aaa.accounting.groups[6], null)
  default_accounting_provider_group_8 = try(local.device_config[each.key].aaa.accounting.groups[7], null)

  # PKI key pairs (pkiKeyRing) — data model path: crypto.keys
  pki_key_pairs = length(try(local.device_config[each.key].crypto.keys, [])) > 0 ? { for key in try(local.device_config[each.key].crypto.keys, []) : key.label => {
    key_type   = try(local.crypto_key_type_map[key.type], null)
    modulus    = try(key.modulus, null) != null ? "mod${key.modulus}" : null
    exportable = try(key.exportable, null)
  } } : null

  # PKI trustpoints (pkiTP) — data model path: crypto.ca_trustpoints
  pki_trustpoints = length(try(local.device_config[each.key].crypto.ca_trustpoints, [])) > 0 ? { for tp in try(local.device_config[each.key].crypto.ca_trustpoints, []) : tp.name => {
    enrollment_type  = try(tp.enrollment_terminal, null) == null ? null : (try(tp.enrollment_terminal) ? "terminal" : "none")
    key_pair         = try(tp.rsakeypair, null) != null ? tp.rsakeypair : try(tp.ecckeypair, null)
    key_type         = try(tp.rsakeypair, null) != null ? "Type_RSA" : try(tp.ecckeypair, null) != null ? "Type_ECC" : null
    ca_bundle        = try(tp.cabundle, null)
    revocation_check = length(try(tp.revocation_check, [])) > 0 ? join("-", tp.revocation_check) : null
    ocsp_url         = try(tp.ocsp_url, null)
  } } : null

  depends_on = [
    nxos_cli.cli_pre_9,
    nxos_feature.feature,
    nxos_access_list.access_list,
  ]
}
