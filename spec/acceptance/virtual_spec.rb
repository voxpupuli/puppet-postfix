# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::virtual' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          mta       => true,
          relayhost => 'direct',
        }
        postfix::virtual {
          'user@example.com':
            destination => ['root', 'postmaster'];
          '@example.org':
            destination => 'root';
        }
      PUPPET
    end
  end

  describe command('postmap -q user@example.com "$(postconf -h virtual_alias_maps)"') do
    its(:stdout) { is_expected.to eq "root, postmaster\n" }
  end

  describe command('postmap -q @example.org "$(postconf -h virtual_alias_maps)"') do
    its(:stdout) { is_expected.to eq "root\n" }
  end

  context 'with ensure => absent' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PUPPET
          class { 'postfix':
            mta       => true,
            relayhost => 'direct',
          }
          postfix::virtual { '@example.org':
            ensure      => absent,
            destination => 'root',
          }
        PUPPET
      end
    end

    describe command('postmap -q @example.org "$(postconf -h virtual_alias_maps)"') do
      its(:exit_status) { is_expected.to eq 1 }
    end
  end
end
