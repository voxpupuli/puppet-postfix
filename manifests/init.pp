# @summary The top-level class, to install and configure Postfix
#
# This class provides a basic setup of Postfix with local and remote
# delivery and an SMTP server listening on the loopback interface.
#
# @example Default Postfix with listen address
#   class { 'postfix':
#     smtp_listen => '192.168.1.10',
#   }
#
# @example Minimal MTA setup
#   # This class configures a minimal MTA, delivering mail to
#   # $mydestination. Either a valid relay host or the special
#   # word 'direct' is required ($relayhost) for outbound email.
#   #
#   # transport & virtual maps get configured and can be populated with
#   # postfix::transport and postfix::virtual
#   #
#   class { 'postfix':
#     relayhost     => 'mail.example.com',
#     smtp_listen   => '0.0.0.0',
#     mydestination => '$myorigin, myapp.example.com',
#     mta           => true,
#   }
#
# @example Configure Postfix as satellite
#   # This configures all local email (cron, mdadm, etc) to be forwarded
#   # to $root_mail_recipient, using $relayhost as a relay.
#   #
#   # This will call postfix::mta and override its parameters.
#   # You shouldn't call postfix::mta yourself or use mta=true in the postfix class.
#   class { 'postfix':
#     relayhost           => 'mail.example.com',
#     myorigin            => 'toto.example.com',
#     root_mail_recipient => 'the.sysadmin@example.com',
#     satellite           => true,
#   }
#
# @param aliasesseltype
#   Selinux type for /etc/aliases
#
# @param alias_maps
#   A string defining the location of the alias map file.
#   Example: `hash:/etc/other_aliases`
#
# @param amavis_procs
#   Number of amavis scanner processes to spawn
#
# @param chroot
#   A boolean to define if Postfix should be run in a chroot jail or not.
#   If not defined, '-' is used (OS dependant)
#   Example: `true`
#
# @param confdir
#   The base path which should be used as confdir
#
# @param conffiles
#   A hash of postfix::conffile resources
#
# @param configs
#   A hash of postfix::config resources. The hash containing optional configuration values for main.cf.
#   The values are configured using postfix::config.
#   Example: `{'message_size_limit': {'value': '51200000'}}`
#
# @param hashes
#   A hash of postfix::hash resources
#
# @param inet_interfaces
#   A string defining the network interfaces that Postfix will listen on.
#   Defaults to `loopback-only`; set to `all` to accept mail from the network.
#   Example: `127.0.0.1, [::1]`
#
# @param inet_protocols
#   A string defining the internet protocols that Postfix will use.
#   Example: `ipv4`
#
# @param inet_restart_cmd
#   Command used to restart postfix when inet_interfaces or inet_protocols change.
#   Postfix ignores changes to these parameters on reload, so this must be a full restart.
#
# @param ldap
#   A Boolean defining whether to configure Postfix for LDAP use.
#
# @param ldap_base
#   A string defining the LDAP search base to use. This parameter maps to the
#   search_base parameter (ldap_table(5)).
#   Example: `cn=Users,dc=example,dc=com`
#
# @param ldap_host
#   A string defining the LDAP host. This parameter maps to the server_host parameter (ldap_table(5)).
#   Example: `ldaps://ldap.example.com:636 ldap://ldap2.example.com`.
#
# @param ldap_options
#   A free form string or array of strings that can define any LDAP options to be passed through (ldap_table(5)).
#   Example: `start_tls = yes`.
#
# @param ldap_bind_pw
#   A password that is to be provided separately (eyaml) from ldap_options
#
# @param ldap_packages
#   An array of package names to install for LDAP support if $ldap is true.
#
# @param lookup_table_type
#   Table format type as described in http://www.postfix.org/DATABASE_README.html#types.
#   Type has to be supported by system, see "postconf -m" for supported types.
#
# @param mailaliases
#   A hash of postfix::mailalias resources. The hash containing optional configuration values for main.cf.
#   The values are configured using postfix::mailalias.
#   Example: `{'nobody': {'ensure': 'present', 'recipient': 'root'}}`
#
# @param mail_user
#   A string defining the mail user, and optionally group, to execute external commands as.
#   This parameter maps to the user parameter (pipe(8)).
#   Example: `vmail:vmail`.
#
# @param mailman
#   A Boolean defining whether to configure a basic smtp server that is able to work for the
#   mailman mailing list manager.
#
# @param mailq_path
#   Optional path for the mailq_path parameter in main.cf.
#
# @param mailx_ensure
#   Installs mailx package
#
# @param mailx_package
#   Name of package that provides mailx
#
# @param maincf_source
#   A string defining the location of a skeleton main.cf file to be used. The default file
#   supplied is blank. However, if the main.cf file already exists on the system the contents
#   will **NOT** be replaced by the contents from maincf_source.
#   Example: `puppet:///modules/some/other/location/main.cf`.
#
# @param manage_aliases
#   Manage $alias_maps file
#
# @param manage_conffiles
#   A Boolean defining whether the puppet module should replace the configuration files for postfix.
#   This setting currently effects only the following files:
#   - /etc/mailname
#   - /etc/postfix/master.cf
#
#   This setting does NOT effect the following files:
#   - /etc/aliases
#   - /etc/postfix/main.cf
#
# @param manage_mailname
#   A Boolean defining whether the puppet module should manage '/etc/mailname'.
#   See also $manage_conffiles
#
# @param manage_mailx
#   A Boolean defining whether the puppet module should manage the mailx package. See also $mailx_ensure.
#
# @param manage_root_alias
#   Wheter to manage the mailalias for root user
#
# @param maps
#   A hash of postfix::map resources
#
# @param master_bounce_command
#   The bounce command which should be used in master.cf
#
# @param master_defer_command
#   The defer command which should be used in master.cf
#
# @param master_entries
#   Array of strings containing additional entries for the /etc/postfix/master.cf file.
#   Example: `['submission inet n       -       n       -       -       smtpd']`.
#
# @param master_os_template
#   Path to the master template
#
# @param master_smtp
#   A string to define the smtp line in the /etc/postfix/master.cf file.
#   If this is defined the smtp_listen parameter will be ignored.
#   Example: `smtp      inet  n       -       n       -       -       smtpd`.
#
# @param master_smtps
#   A string to define the smtps line in the /etc/postfix/master.cf file.
#   Example: `smtps     inet  n       -       n       -       -       smtpd`.
#
# @param master_submission
#   A string to define the submission line in the /etc/postfix/master.cf file.
#   Example: `submission inet n       -       n       -       -       smtpd`.
#
# @param mastercf_content
#   Set the content parameter for the master.cf file resource.
#
# @param mastercf_source
#   A string defining the location of a skeleton master.cf file to be used.
#   Example: `puppet:///modules/some/other/location/master.cf`.
#
# @param mastercf_template
#   Set the epp template path which will be used for master.cf file resource.
#
# @param masquerade_classes
#   Postfix config parameter masquerade_classes as an array.
#   What addresses are subject to address masquerading.
#   Example: `['envelope_sender', 'envelope_recipient', 'header_sender', 'header_recipient']`
#
#
# @param masquerade_domains
#   An array defining the masquerade_domains to use.
#   The order of elements matters here, so be aware of how you define the elements.
#   Example: `['foo.example.com', 'example.com']`
#
# @param masquerade_exceptions
#   An array defining the masquerade_exceptions to use. This optional list of user names that are not
#   subjected to address masquerading, even when their addresses match $masquerade_domains.
#   Example: `['root']`
#
# @param mta_bin_path
#   An optional path for mta 'alternative'.
#   Example: `'/usr/sbin/sendmail.postfix'`
#
# @param mta
#   A Boolean to define whether to configure Postfix as a mail transfer agent.
#   This option is mutually exclusive with the satellite Boolean.
#
# @param mydestination
#   A string to define the mydestination parameter in main.cf (postconf(5)).
#   Example: `example.com, foo.example.com`.
#
# @param mynetworks
#   A string to define the mynetworks parameter that holds trusted remote smtp clients (postconf(5)).
#   Example: `127.0.0.0/8, [::1]/128`.
#
# @param myorigin
#   A string to define the myorigin parameter that holds the domain name that mail appears to come from (postconf(5)).
#   Example: `example.com`
#
# @param newaliases_path
#   Optional path for the newaliases_path parameter in main.cf.
#
# @param postfix_ensure
#   The ensure value of the postfix package
#
# @param postfix_package
#   Name of package that provides postfix
#
# @param relayhost
#   A string to define the relayhost parameter (postconf(5)).
#   Example: `smtp.example.com`.
#   When `mta` or `satellite` is `true`, this parameter is required.
#   Set it to a relay host, or to the special value `direct`.
#   `direct` is not a relay host: it makes Postfix deliver directly,
#   and the module writes an empty `relayhost` setting.
#   Any other value is written to `relayhost` verbatim.
#
# @param restart_cmd
#   Command to use when restarting postfix
#
# @param restart_on_inet_changes
#   Whether to restart postfix when inet_interfaces or inet_protocols change.
#   Postfix ignores changes to these parameters on reload, so a full restart is required.
#   Set to false to apply them yourself, e.g. during a maintenance window.
#
# @param root_group
#   The group permission name for the main.cf and master.cf files.
#
# @param root_mail_recipient
#   A string to define the e-mail address to which all mail directed to root should go (aliases(5)).
#   Example: `root_catch@example.com`.
#
# @param satellite
#   A Boolean to define whether to configure Postfix as a satellite relay host.
#   This setting is mutually exclusive with the mta Boolean.
#
# @param seltype
#   Selinux type for /etc/postfix/* config files
#
# @param sendmail_path
#   Optional path for the sendmail_path parameter in main.cf.
#
# @param service_enabled
#   Defines if the service 'postfix' is enabled on the system
#
# @param service_ensure
#   Defines the service state of 'postfix' service
#
# @param service_name
#   The name of the 'postfix' service resource. Override this to match the
#   unit name used by other modules (for example 'postfix.service').
#
# @param smtp_listen
#   A string or an array of strings to define the IPs on which to listen in master.cf.
#   This can also be set to 'all' to listen on the interfaces set by inet_interfaces.
#   If master_smtp is defined smtp_listen will not be used.
#   Example: `::1`.
#
# @param transports
#   A hash of postfix::transport resources
#
# @param use_amavisd
#   A Boolean to define whether to configure master.cf to allow the use of the amavisd scanner.
#
# @param use_dovecot_lda
#   A Boolean to define whether to configure master.cf to use dovecot as the local delivery agent.
#
# @param use_schleuder
#   A Boolean to define whether to configure master.cf to use the Schleuder GPG-enabled mailing list.
#   Can be also set to an integer `2` to use Schleuder v2 instead of v3.
#
# @param use_sympa
#   A Boolean to define whether to configure master.cf to use the Sympa mailing list management software.
#
# @param virtuals
#   A hash of postfix::virtual resources
#
# @param canonicals
#   A hash of postfix::canonical resources
#
class postfix (
  Optional[String[1]] $aliasesseltype = undef,
  String $alias_maps = 'hash:/etc/aliases',
  Integer $amavis_procs = 2,
  Optional[Boolean] $chroot = undef,
  Stdlib::Absolutepath $confdir = '/etc/postfix',
  Hash $conffiles = {},
  Hash $configs = {},
  Hash $hashes = {},
  String $inet_interfaces = 'loopback-only',
  String $inet_protocols = 'all',
  String[1] $inet_restart_cmd = '/usr/bin/systemctl restart postfix',
  Boolean $ldap = false,
  Optional[String] $ldap_base = undef,
  Optional[String] $ldap_host = undef,
  Optional[Variant[String[1],Array[String[1]]]] $ldap_options = undef,
  Optional[String[1]] $ldap_bind_pw = undef,
  Array[String[1]] $ldap_packages = [],
  String $lookup_table_type = 'hash',
  Hash $mailaliases = {},
  String $mail_user = 'vmail', # postfix_mail_user
  Boolean $mailman = false,
  Optional[Stdlib::Absolutepath] $mailq_path = undef,
  String $mailx_ensure = 'present',
  String[1] $mailx_package = 'mailx',
  String $maincf_source = "puppet:///modules/${module_name}/main.cf",
  Boolean $manage_aliases = true, # $alias_maps
  Boolean $manage_conffiles = true,
  Boolean $manage_mailname = true,
  Boolean $manage_mailx = true,
  Boolean $manage_root_alias = true,
  Hash $maps = {},
  String $master_bounce_command = 'bounce',
  String $master_defer_command = 'bounce',
  Array[String] $master_entries = [], # postfix_master_entries
  String[1] $master_os_template = "${module_name}/master.cf.default.erb",
  Optional[String] $master_smtp = undef, # postfix_master_smtp
  Optional[String] $master_smtps = undef, # postfix_master_smtps
  Optional[String] $master_submission = undef, # postfix_master_submission
  Optional[String] $mastercf_content = undef,
  Optional[String] $mastercf_source = undef,
  Optional[String] $mastercf_template = undef,
  Optional[Array[String[1]]] $masquerade_classes = undef,
  Optional[Array[String[1]]] $masquerade_domains = undef,
  Optional[Array[String[1]]] $masquerade_exceptions = undef,
  Optional[Stdlib::Absolutepath] $mta_bin_path = undef,
  Boolean $mta = false,
  String $mydestination = '$myhostname, localhost.$mydomain, localhost', # postfix_mydestination
  String $mynetworks = '127.0.0.0/8 [::ffff:127.0.0.0]/104 [::1]/128', # postfix_mynetworks
  String $myorigin = $facts['networking']['fqdn'],
  Optional[Stdlib::Absolutepath] $newaliases_path = undef,
  String $postfix_ensure = 'present',
  String[1] $postfix_package = 'postfix',
  Optional[String] $relayhost = undef, # postfix_relayhost
  String[1] $restart_cmd = '/usr/bin/systemctl reload postfix',
  Boolean $restart_on_inet_changes = true,
  String $root_group = 'root',
  Variant[Array[String], String] $root_mail_recipient = 'nobody', # root_mail_recipient
  Boolean $satellite = false,
  Optional[String[1]] $seltype = undef,
  Optional[Stdlib::Absolutepath] $sendmail_path = undef,
  Boolean $service_enabled =  true,
  String $service_ensure = 'running',
  Optional[String[1]] $service_name = undef,
  Variant[Array[String[1]], String[1]] $smtp_listen = 'all', # postfix_smtp_listen
  Hash $transports = {},
  Boolean $use_amavisd = false, # postfix_use_amavisd
  Boolean $use_dovecot_lda = false, # postfix_use_dovecot_lda
  Variant[Integer[2, 3], Boolean] $use_schleuder = false, # postfix_use_schleuder
  Boolean $use_sympa = false, # postfix_use_sympa
  Hash $virtuals = {},
  Hash[String[1], Hash[String[1], Any]] $canonicals = {},
) {
  if (
    ($mastercf_source and $mastercf_content) or
    ($mastercf_source and $mastercf_template) or
    ($mastercf_content and $mastercf_template) or
    ($mastercf_source and $mastercf_content and $mastercf_template)
  ) {
    fail('mastercf_source, mastercf_content and mastercf_template are mutually exclusive')
  }

  $_smtp_listen = $mailman ? {
    true    => '0.0.0.0',
    default => $smtp_listen,
  }

  $all_alias_maps = $ldap ? {
    false => $alias_maps,
    true  => "${alias_maps}, ldap:${confdir}/ldap-aliases.cf",
  }

  $configs.each |$key, $value| {
    postfix::config { $key:
      * => $value,
    }
  }

  $mailaliases.each |$key, $value| {
    postfix::mailalias { $key:
      * => $value,
    }
  }

  $transports.each |$key, $value| {
    postfix::transport { $key:
      * => $value,
    }
  }

  $virtuals.each |$key, $value| {
    postfix::virtual { $key:
      * => $value,
    }
  }

  $canonicals.each |$key, $value| {
    postfix::canonical { $key:
      * => $value,
    }
  }

  $hashes.each |$key, $value| {
    postfix::hash { $key:
      * => $value,
    }
  }

  $conffiles.each |$key, $value| {
    postfix::conffile { $key:
      * => $value,
    }
  }

  $maps.each |$key, $value| {
    postfix::map { $key:
      * => $value,
    }
  }

  contain 'postfix::packages'
  contain 'postfix::files'
  contain 'postfix::service'

  Class['postfix::packages']
  -> Class['postfix::files']
  ~> Class['postfix::service']

  # Kept out of postfix::service: every main.cf change refreshes that class,
  # which would restart postfix instead of reloading it.
  if $restart_on_inet_changes and $service_ensure in ['running', 'true'] {
    exec { 'restart postfix on inet change':
      command     => $inet_restart_cmd,
      path        => $facts['path'],
      refreshonly => true,
      subscribe   => Postfix::Config['inet_interfaces', 'inet_protocols'],
      require     => Service[$service_name],
    }
  }

  if $ldap {
    include postfix::ldap
  }

  if $mta {
    if $satellite {
      fail('enabling both the $mta and $satellite parameters is not supported. Please disable one.')
    }
    include postfix::mta
  }

  if $satellite {
    if $mta {
      fail('enabling both the $mta and $satellite parameters is not supported. Please disable one.')
    }
    include postfix::satellite
  }

  if $mailman {
    include postfix::mailman
  }
}
