# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix relayhost without mta or satellite' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          relayhost => '[relay.example.com]:587',
        }
      PUPPET
    end
  end

  describe command('postconf -h relayhost') do
    its(:stdout) { is_expected.to eq "[relay.example.com]:587\n" }
  end
end
