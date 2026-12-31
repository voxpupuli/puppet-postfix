# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix with satellite' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          satellite           => true,
          relayhost           => '[relay.example.com]',
          myorigin            => 'example.com',
          root_mail_recipient => 'admin@example.com',
        }
      PUPPET
    end
  end

  describe command('postconf -n relayhost myorigin') do
    its(:stdout) { is_expected.to include('relayhost = [relay.example.com]') }
    its(:stdout) { is_expected.to include('myorigin = example.com') }
  end

  describe command('postmap -q @example.com "$(postconf -h virtual_alias_maps)"') do
    its(:stdout) { is_expected.to eq "root\n" }
  end

  describe command('postalias -q root "$(postconf -h alias_maps)"') do
    its(:stdout) { is_expected.to eq "admin@example.com\n" }
  end

  describe command('postfix check') do
    its(:exit_status) { is_expected.to eq 0 }
  end
end
