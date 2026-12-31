# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::canonical' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        include postfix
        postfix::hash { '/etc/postfix/recipient_canonical':
          ensure => present,
        }
        postfix::config { 'recipient_canonical_maps':
          value => "${postfix::lookup_table_type}:/etc/postfix/recipient_canonical",
        }
        postfix::canonical { 'user@example.com':
          file        => '/etc/postfix/recipient_canonical',
          ensure      => present,
          destination => 'root',
        }
      PUPPET
    end
  end

  describe command('postmap -q user@example.com "$(postconf -h recipient_canonical_maps)"') do
    its(:stdout) { is_expected.to eq "root\n" }
  end

  describe command('postfix check') do
    its(:exit_status) { is_expected.to eq 0 }
  end
end
