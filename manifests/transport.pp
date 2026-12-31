# @summary Manage the transport map of postfix
#
# Manages content of the /etc/postfix/transport map.
#
# @example Simple transport map config
#   # The hash and transport_maps are not needed with mta or satellite
#   # enabled: those already declare them.
#   include postfix
#   postfix::hash { '/etc/postfix/transport':
#     ensure => present,
#   }
#   postfix::config { 'transport_maps':
#     value => 'hash:/etc/postfix/transport, regexp:/etc/postfix/transport_regexp',
#   }
#   postfix::transport {
#     'mailman.example.com':
#        ensure      => present,
#        destination => 'mailman';
#   }
#
# @example Regexp map
#   # The augeas lens only supports plain (hash) lookup keys. Manage regexp
#   # and pcre maps as a whole file with postfix::map instead.
#   postfix::map { 'transport_regexp':
#     type    => 'regexp',
#     content => "/^user-.*@mydomain\\.com$/ slow:\n",
#   }
#
# @param ensure
#   Defines whether the transport entry is present or not. Value can either be present or absent.
#
# @param destination
#   The destination to be delivered to (transport(5)).
#   Example: `mailman`.
#
# @param nexthop
#   A string to define where and how to deliver the mail (transport(5)).
#   Without destination, the default transport is used (`:nexthop`).
#   Example: `[smtp.google.com]:25`.
#
# @param file
#   Where to create the file. If not defined "${postfix::confdir}/transport"
#   will be used as path.
#
# @see https://www.postfix.org/transport.5.html
#
define postfix::transport (
  Enum['present', 'absent'] $ensure = 'present',
  Optional[String] $destination = undef,
  Optional[String] $nexthop = undef,
  Optional[Stdlib::Absolutepath] $file = undef,
) {
  include postfix

  $_file = pick($file, "${postfix::confdir}/transport")

  # A leading ':' (empty transport) is added below when destination is unset.
  $_nexthop = $nexthop.then |$n| { $n.regsubst(/^:/, '') }

  case $ensure {
    'present': {
      if ($destination) {
        $change_destination = "set pattern[. = '${name}']/transport '${destination}'"
      } else {
        $change_destination = "clear pattern[. = '${name}']/transport"
      }

      # host/port nodes come from entries written by older versions of this module.
      if ($_nexthop) {
        $change_nexthop = [
          "rm pattern[. = '${name}']/host",
          "rm pattern[. = '${name}']/port",
          "set pattern[. = '${name}']/nexthop '${_nexthop}'",
        ]
      } else {
        $change_nexthop = [
          "clear pattern[. = '${name}']/nexthop",
          "rm pattern[. = '${name}']/host",
          "rm pattern[. = '${name}']/port",
        ]
      }

      $changes = flatten(
        [
          "set pattern[. = '${name}'] '${name}'",
          $change_destination,
          $change_nexthop,
        ],
      )
    }

    'absent': {
      $changes = "rm pattern[. = '${name}']"
    }

    default: {
      fail "\$ensure must be either 'present' or 'absent', got '${ensure}'"
    }
  }

  augeas { "Postfix transport - ${name}":
    lens    => 'Postfix_Transport_Port.lns',
    incl    => $_file,
    changes => $changes,
  }

  if defined(Package['postfix']) {
    Package['postfix'] -> Postfix::Transport[$title]
  }

  if defined(Postfix::Hash[$_file]) {
    Postfix::Transport[$title] ~> Postfix::Hash[$_file]
  }
}
