# @summary Manages the contents of the virtual map.
#
# Manages content of the /etc/postfix/virtual map.
#
# @example Minimum Requirements
#   # Not needed with mta or satellite enabled: they already declare
#   # the virtual hash and set virtual_alias_maps.
#   include postfix
#   postfix::hash { "/etc/postfix/virtual":
#     ensure => present,
#   }
#   postfix::config { "virtual_alias_maps":
#     value => "hash:/etc/postfix/virtual"
#   }
#
# @example Route mail to local users
#   postfix::virtual { "user@example.com":
#     ensure      => present,
#     destination => ['root', 'postmaster'],
#   }
#
# @example Regexp map
#   # The augeas lens only supports plain (hash) lookup keys. Manage regexp
#   # and pcre maps as a whole file with postfix::map instead.
#   postfix::map { 'virtual_regexp':
#     type    => 'regexp',
#     content => "/^postmaster@/ root\n",
#   }
#   postfix::config { 'virtual_alias_maps':
#     value => 'hash:/etc/postfix/virtual, regexp:/etc/postfix/virtual_regexp',
#   }
#
# @example Route mail bound for 'user@example.com' to root.
#   postfix::virtual {'user@example.com':
#       ensure      => present,
#       destination => 'root',
#   }
#
# @param ensure
#   A string whose valid values are present or absent.
#
# @param destination
#   A string defining where the e-mails will be delivered to, (virtual(8)).
#   Example: `root`
#
# @param file
#   A string defining the location of the virtual map, pre hash.
#   If not defined "${postfix::confdir}/virtual" will be used as path.
#   Example: `/etc/postfix/my_virtual_map`.
#
# @see https://www.postfix.org/virtual.8.html
#
define postfix::virtual (
  Variant[String, Array[String]] $destination,
  Enum['present', 'absent'] $ensure = 'present',
  Optional[Stdlib::Absolutepath] $file = undef
) {
  include postfix

  $_file = pick($file, "${postfix::confdir}/virtual")

  if [$name, $destination].flatten.any |$value| { $value =~ /\$/ } {
    fail("postfix::virtual '${name}': '\$' not supported by the Postfix_Virtual lens, see README.md")
  }

  $dest_sets = [$destination].flatten.map |$i, $d| {
    $idx = $i+1
    "set \$entry/destination[${idx}] '${d}'"
  }

  case $ensure {
    'present': {
      $changes = [
        "defnode entry pattern[. = '${name}'] '${name}'",
        'rm $entry/destination',
        $dest_sets,
      ].flatten
    }

    'absent': {
      $changes = "rm pattern[. = '${name}']"
    }

    default: {
      fail "\$ensure must be either 'present' or 'absent', got '${ensure}'"
    }
  }

  augeas { "Postfix virtual - ${name}":
    incl    => $_file,
    lens    => 'Postfix_Virtual.lns',
    changes => $changes,
  }

  if defined(Package['postfix']) {
    Package['postfix'] -> Postfix::Virtual[$title]
  }

  if defined(Postfix::Hash[$_file]) {
    Postfix::Virtual[$title] ~> Postfix::Hash[$_file]
  }
}
