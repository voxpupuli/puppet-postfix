# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix satellite as null client' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          satellite     => true,
          relayhost     => '[relay.example.com]',
          myorigin      => 'example.com',
          mydestination => '',
        }
      PUPPET
    end
  end

  describe file('/etc/postfix/main.cf') do
    its(:content) { is_expected.to match %r{^mydestination =\s*$} }
  end

  describe command('postfix check') do
    its(:exit_status) { is_expected.to eq 0 }
  end
end
