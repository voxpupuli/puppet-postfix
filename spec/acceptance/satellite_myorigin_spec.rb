# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix satellite with myorigin => $myhostname' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          satellite => true,
          relayhost => '[relay.example.com]',
          myorigin  => '$myhostname',
        }
      PUPPET
    end
  end

  describe command('postconf -h myorigin') do
    its(:stdout) { is_expected.to eq "$myhostname\n" }
  end

  describe command('postmap -q "@$(/opt/puppetlabs/bin/facter networking.fqdn)" "$(postconf -h virtual_alias_maps)"') do
    its(:stdout) { is_expected.to eq "root\n" }
  end
end
