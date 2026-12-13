# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix class' do
  context 'default parameters' do
    it 'works idempotently with no errors' do
      pp = <<-EOS
        # Make sure the default mailer is stopped in docker containers
        if fact('os.name') == 'Debian' {
          service { 'exim4':
            ensure    => stopped,
            hasstatus => false,
            before    => Class['postfix'],
          }
        }
        if fact('os.family') == 'RedHat' {
          service { 'sendmail':
            ensure    => stopped,
            hasstatus => false,
            before    => Class['postfix'],
          }
        }

        include postfix
      EOS

      # RHEL8 and RHEL9 have postfix running, therefore idempotency takes 3 OpenVox runs
      shell('systemctl stop postfix || true')
      # Run it twice and test for idempotency
      apply_manifest(pp, catch_failures: true, debug: false)
      apply_manifest(pp, catch_changes: true, debug: false)
    end

    describe package('postfix') do
      it { is_expected.to be_installed }
    end

    describe service('postfix') do
      it { is_expected.to be_enabled }
      it { is_expected.to be_running }
    end

    describe file('/etc/aliases', '/usr/bin/mailx') do
      it { is_expected.to exist }
    end

    describe port(25) do
      it { is_expected.to be_listening.on('127.0.0.1').with('tcp') }
      it { is_expected.not_to be_listening.on('0.0.0.0').with('tcp') }
    end
  end

  context 'default parameters with manage_aliase as false' do
    it 'works idempotently with no errors and with your own configuration of /etc/aliases' do
      pp = <<-EOS
        # Make sure the default mailer is stopped in docker containers
        if fact('os.name') == 'Debian' {
          service { 'exim4':
            ensure    => stopped,
            hasstatus => false,
            before    => Class['postfix'],
          }
        }
        if fact('os.family') == 'RedHat' {
          service { 'sendmail':
            ensure    => stopped,
            hasstatus => false,
            before    => Class['postfix'],
          }
        }
        class { 'postfix':
          manage_aliases => false,
        }
      EOS

      # Run it twice and test for idempotency
      apply_manifest(pp, catch_failures: true)
      apply_manifest(pp, catch_changes: true)
    end
  end

  # Postfix ignores inet_interfaces changes on reload: the module must restart it.
  # With smtp_listen => 'all', smtp has no address in master.cf and follows inet_interfaces.
  context 'when inet_interfaces changes' do
    def apply_inet(inet)
      pp = <<-EOS
        class { 'postfix':
          smtp_listen     => 'all',
          inet_interfaces => '#{inet}',
          inet_protocols  => 'ipv4',
          manage_aliases  => false,
        }
      EOS
      apply_manifest(pp, catch_failures: true)
      apply_manifest(pp, catch_changes: true)
    end

    context 'to loopback' do
      it('restarts postfix') { apply_inet('127.0.0.1') }

      describe port(25) do
        it { is_expected.to be_listening.on('127.0.0.1').with('tcp') }
        it { is_expected.not_to be_listening.on('0.0.0.0').with('tcp') }
      end
    end

    context 'to all' do
      it('restarts postfix') { apply_inet('all') }

      describe port(25) do
        it { is_expected.to be_listening.on('0.0.0.0').with('tcp') }
        it { is_expected.not_to be_listening.on('127.0.0.1').with('tcp') }
      end
    end
  end

  # Only inet_interfaces/inet_protocols changes need a restart: any other
  # main.cf change must keep the reload, so the master process survives.
  context 'when only myorigin changes' do
    def apply_myorigin(myorigin)
      pp = <<-EOS
        class { 'postfix':
          smtp_listen     => 'all',
          inet_interfaces => 'all',
          inet_protocols  => 'ipv4',
          manage_aliases  => false,
          myorigin        => '#{myorigin}',
        }
      EOS
      apply_manifest(pp, catch_failures: true)
      apply_manifest(pp, catch_changes: true)
    end

    def master_pid
      shell('cat "$(postconf -h queue_directory)/pid/master.pid"').stdout.strip
    end

    it 'does not restart postfix' do
      apply_myorigin('before.example.com')
      pid_before = master_pid

      apply_myorigin('after.example.com')

      expect(master_pid).to eq(pid_before)
    end
  end
end
