# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::transport with a bracketed nexthop' do
  before(:all) do
    # Entry as written by older versions of this module
    apply_manifest("class { 'postfix': mta => true, relayhost => 'direct' }", catch_failures: true)
    shell('echo "old.example.com [relay.example.com]:25" >> /etc/postfix/transport')
  end

  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          mta       => true,
          relayhost => 'direct',
        }
        postfix::transport {
          'gmail.com':
            destination => 'smtp',
            nexthop     => '[smtp.google.com]:25';
          'a.example.com':
            destination => 'relay',
            nexthop     => '[smarthost.example.com]';
          'b.example.com':
            nexthop     => '[10.0.0.1]:587';
          'c.example.com':
            nexthop     => ':[10.0.0.2]';
          'v6.example.com':
            destination => 'smtp',
            nexthop     => '[ipv6:2001:db8::1]:25';
          'old.example.com':
            destination => 'smtp',
            nexthop     => '[relay.example.com]:25';
        }
      PUPPET
    end
  end

  {
    'gmail.com' => 'smtp:[smtp.google.com]:25',
    'a.example.com' => 'relay:[smarthost.example.com]',
    'b.example.com' => ':[10.0.0.1]:587',
    'c.example.com' => ':[10.0.0.2]',
    'v6.example.com' => 'smtp:[ipv6:2001:db8::1]:25',
    'old.example.com' => 'smtp:[relay.example.com]:25',
  }.each do |pattern, result|
    describe command("postmap -q #{pattern} \"$(postconf -h transport_maps)\"") do
      its(:stdout) { is_expected.to eq "#{result}\n" }
    end
  end
end
