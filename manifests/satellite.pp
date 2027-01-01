# @summary Configure Postfix as satellite
#
# @api private
#
class postfix::satellite (
  $mydestination = undef,
  $mynetworks = undef,
  $relayhost = undef,
  $masquerade_classes = undef,
  $masquerade_domains = undef,
  $masquerade_exceptions = undef,
) {
  assert_private()
  include postfix

  assert_type(Pattern[/^\S+$/], $postfix::myorigin)

  $_mydestination = $mydestination.lest || { $postfix::mydestination }
  $_mynetworks = pick($mynetworks, $postfix::mynetworks)
  $_relayhost = [$relayhost, $postfix::relayhost].filter |$value| { $value =~ NotUndef and $value != '' }[0]
  $_masquerade_classes    = $masquerade_classes.lest || { $postfix::masquerade_classes }
  $_masquerade_domains    = $masquerade_domains.lest || { $postfix::masquerade_domains }
  $_masquerade_exceptions = $masquerade_exceptions.lest || { $postfix::masquerade_exceptions }

  class { 'postfix::mta':
    mydestination         => $_mydestination,
    mynetworks            => $_mynetworks,
    relayhost             => $_relayhost,
    masquerade_classes    => $_masquerade_classes,
    masquerade_domains    => $_masquerade_domains,
    masquerade_exceptions => $_masquerade_exceptions,
  }

  $_domain = $facts['networking']['domain']
  $_myorigin = $postfix::myorigin.regsubst(/\$(?:myhostname\b|\{myhostname\}|\(myhostname\))/, $facts['networking']['fqdn'], 'G')
  $_virtual_domain = $_domain ? {
    undef   => $_myorigin,
    default => $_myorigin.regsubst(/\$(?:mydomain\b|\{mydomain\}|\(mydomain\))/, $_domain, 'G'),
  }

  if '$' in $_virtual_domain {
    fail("postfix::satellite cannot resolve myorigin '${postfix::myorigin}' to a domain; use a literal domain, \$myhostname or \$mydomain")
  }

  postfix::virtual { "@${_virtual_domain}":
    ensure      => 'present',
    destination => 'root',
  }
}
