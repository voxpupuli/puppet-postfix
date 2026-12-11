# @summary Manage service resources for postfix
#
# @api private
#
class postfix::service {
  assert_private()

  $manage_aliases = $postfix::manage_aliases

  service { 'postfix':
    ensure    => $postfix::service_ensure,
    enable    => $postfix::service_enabled,
    hasstatus => true,
    restart   => $postfix::restart_cmd,
    subscribe => Package['postfix'],
    require   => Class['postfix::files'],
  }

  if $postfix::restart_on_inet_changes and $postfix::service_ensure in ['running', 'true'] {
    exec { 'restart postfix on inet change':
      command     => regsubst($postfix::restart_cmd, '(?<![\w-])(reload|refresh)(?![\w-])', 'restart'),
      path        => $facts['path'],
      refreshonly => true,
      subscribe   => Postfix::Config['inet_interfaces', 'inet_protocols'],
      require     => Service['postfix'],
    }
  }

  # Aliases
  if $manage_aliases {
    exec { 'newaliases':
      command     => 'newaliases',
      path        => $facts['path'],
      refreshonly => true,
      subscribe   => File[regsubst($postfix::alias_maps, '^.*:', '')],
      require     => Service['postfix'],
    }
  }
  if $postfix::mta_bin_path {
    alternatives { 'mta':
      path    => $postfix::mta_bin_path,
      require => Service['postfix'],
    }
  }
}
