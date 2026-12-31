# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::config' do
  context 'with ensure => present' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PUPPET
          include postfix
          postfix::config {
            'smtpd_banner':       value => '$myhostname ESMTP';
            'message_size_limit': value => '20480000';
            'delay_warning_time': value => '4h';
          }
        PUPPET
      end
    end

    describe command('postconf -n smtpd_banner message_size_limit delay_warning_time') do
      its(:stdout) { is_expected.to include('smtpd_banner = $myhostname ESMTP') }
      its(:stdout) { is_expected.to include('message_size_limit = 20480000') }
      its(:stdout) { is_expected.to include('delay_warning_time = 4h') }
    end
  end

  context 'with ensure => absent and blank' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PUPPET
          include postfix
          postfix::config {
            'message_size_limit': ensure => absent;
            'delay_warning_time': ensure => blank;
          }
        PUPPET
      end
    end

    describe file('/etc/postfix/main.cf') do
      its(:content) { is_expected.not_to match %r{^message_size_limit} }
      its(:content) { is_expected.to match %r{^delay_warning_time =\s*$} }
    end
  end

  describe command('postfix check') do
    its(:exit_status) { is_expected.to eq 0 }
  end
end
