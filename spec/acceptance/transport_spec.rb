# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::transport' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          mta       => true,
          relayhost => 'direct',
        }
        postfix::transport {
          'local.example.com':
            destination => 'local';
          'slow.example.com':
            destination => 'smtp',
            nexthop     => 'mx.example.com:2025';
          'blocked.example.com':
            destination => 'error',
            nexthop     => 'mail for blocked.example.com is not deliverable';
          'default.example.com':;
        }
      PUPPET
    end
  end

  {
    'local.example.com' => 'local:',
    'slow.example.com' => 'smtp:mx.example.com:2025',
    'blocked.example.com' => 'error:mail for blocked.example.com is not deliverable',
    'default.example.com' => ':',
  }.each do |pattern, result|
    describe command("postmap -q #{pattern} \"$(postconf -h transport_maps)\"") do
      its(:stdout) { is_expected.to eq "#{result}\n" }
    end
  end

  context 'with ensure => absent' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PUPPET
          class { 'postfix':
            mta       => true,
            relayhost => 'direct',
          }
          postfix::transport { 'slow.example.com':
            ensure => absent,
          }
        PUPPET
      end
    end

    describe command('postmap -q slow.example.com "$(postconf -h transport_maps)"') do
      its(:exit_status) { is_expected.to eq 1 }
    end
  end
end
