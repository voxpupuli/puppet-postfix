# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix master.cf' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          smtp_listen       => ['127.0.0.1', '127.0.0.2'],
          inet_protocols    => 'ipv4',
          master_submission => 'submission inet n - - - - smtpd -o smtpd_tls_security_level=encrypt',
          master_entries    => ['noop unix - n n - - pipe flags=R user=nobody argv=/bin/true'],
        }
      PUPPET
    end
  end

  describe command('postconf -M') do
    its(:stdout) { is_expected.to match %r{^127\.0\.0\.1:smtp\s+inet\b.*smtpd$} }
    its(:stdout) { is_expected.to match %r{^127\.0\.0\.2:smtp\s+inet\b.*smtpd$} }
    its(:stdout) { is_expected.to match %r{^submission\s+inet\b.*smtpd -o smtpd_tls_security_level=encrypt$} }
    its(:stdout) { is_expected.to match %r{^noop\s+unix\b.*pipe flags=R user=nobody argv=/bin/true$} }
  end

  describe port(25) do
    it { is_expected.to be_listening.on('127.0.0.1').with('tcp') }
    it { is_expected.to be_listening.on('127.0.0.2').with('tcp') }
  end

  describe command('postfix check') do
    its(:exit_status) { is_expected.to eq 0 }
  end
end
