# @summary Manages the Postfix related files
#
# @api private
#
class postfix::files {
  assert_private()

  $alias_maps          = $postfix::all_alias_maps
  $amavis_procs        = $postfix::amavis_procs
  $inet_interfaces     = $postfix::inet_interfaces
  $inet_protocols      = $postfix::inet_protocols
  $mail_user           = $postfix::mail_user
  $manage_conffiles    = $postfix::manage_conffiles
  $maincf_source       = $postfix::maincf_source
  $mastercf_source     = $postfix::mastercf_source
  $mastercf_content    = $postfix::mastercf_content
  $mastercf_template   = $postfix::mastercf_template
  $master_smtp         = $postfix::master_smtp
  $master_smtps        = $postfix::master_smtps
  $master_submission   = $postfix::master_submission
  $master_entries      = $postfix::master_entries
  $master_bounce_command = $postfix::master_bounce_command
  $master_defer_command  = $postfix::master_defer_command
  $myorigin            = $postfix::myorigin
  $mailq_path          = $postfix::mailq_path
  $newaliases_path     = $postfix::newaliases_path
  $sendmail_path       = $postfix::sendmail_path
  $manage_mailname     = $postfix::manage_mailname
  $manage_aliases      = $postfix::manage_aliases
  $manage_root_alias   = $postfix::manage_root_alias
  $root_mail_recipient = $postfix::root_mail_recipient
  $chroot              = $postfix::chroot
  $smtp_listen         = $postfix::_smtp_listen
  $use_amavisd         = $postfix::use_amavisd
  $use_dovecot_lda     = $postfix::use_dovecot_lda
  $use_schleuder       = $postfix::use_schleuder
  $use_sympa           = $postfix::use_sympa

  assert_type(Optional[String], $mastercf_source)
  assert_type(Optional[String], $master_smtp)
  assert_type(Optional[String], $master_smtps)

  $jail = $chroot ? {
    true    => 'y',
    default => 'n',
  }

  File {
    replace => $manage_conffiles,
  }

  if $manage_mailname {
    file { '/etc/mailname':
      ensure  => 'file',
      content => "${facts['networking']['fqdn']}\n",
      mode    => '0644',
      seltype => $postfix::seltype,
    }
  }

  # Aliases
  if $manage_aliases {
    file { regsubst($postfix::alias_maps, '^.*:', ''):
      ensure  => 'file',
      content => "# file managed by puppet\n",
      notify  => Exec['newaliases'],
      replace => false,
      seltype => $postfix::aliasesseltype,
    }
  }

  # Config files
  if $mastercf_source {
    $_mastercf_content = undef
  } elsif $mastercf_content {
    $_mastercf_content = $mastercf_content
  } elsif $mastercf_template {
    $_mastercf_content = epp($mastercf_template)
  } else {
    $_mastercf_content = template(
      $postfix::master_os_template,
      'postfix/master.cf.common.erb'
    )
  }

  file { "${postfix::confdir}/master.cf":
    ensure  => 'file',
    content => $_mastercf_content,
    group   => $postfix::root_group,
    mode    => '0644',
    owner   => 'root',
    seltype => $postfix::seltype,
    source  => $mastercf_source,
  }

  # Config files
  file { "${postfix::confdir}/main.cf":
    ensure  => 'file',
    group   => $postfix::root_group,
    mode    => '0644',
    owner   => 'root',
    replace => false,
    seltype => $postfix::seltype,
    source  => $maincf_source,
  }

  postfix::config {
    'alias_maps':       value => $alias_maps;
    'inet_interfaces':  value => $inet_interfaces;
    'inet_protocols':   value => $inet_protocols;
    'myorigin':         value => $myorigin;
  }

  # mta and satellite manage relayhost themselves
  if $postfix::relayhost =~ String[1] and !$postfix::mta and !$postfix::satellite {
    if $postfix::relayhost == 'direct' {
      postfix::config { 'relayhost': ensure => 'blank' }
    } else {
      postfix::config { 'relayhost': value => $postfix::relayhost }
    }
  }

  if $mailq_path {
    postfix::config { 'mailq_path': value => $mailq_path }
  }

  if $newaliases_path {
    postfix::config { 'newaliases_path': value => $newaliases_path }
  }

  if $sendmail_path {
    postfix::config { 'sendmail_path': value => $sendmail_path }
  }

  if $manage_aliases and $manage_root_alias {
    postfix::mailalias { 'root':
      recipient => $root_mail_recipient,
    }
  }
}
