# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix with mta' do
  context 'with a relayhost' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PUPPET
          class { 'postfix':
            mta                => true,
            relayhost          => '[relay.example.com]:587',
            mydestination      => '$myhostname, localhost',
            mynetworks         => '127.0.0.0/8, 10.0.0.0/8',
            masquerade_domains => ['example.com'],
            masquerade_classes => ['envelope_sender', 'header_sender'],
          }
        PUPPET
      end
    end

    describe command('postconf -n relayhost mydestination mynetworks masquerade_domains masquerade_classes') do
      its(:stdout) { is_expected.to include('relayhost = [relay.example.com]:587') }
      its(:stdout) { is_expected.to include('mydestination = $myhostname, localhost') }
      its(:stdout) { is_expected.to include('mynetworks = 127.0.0.0/8, 10.0.0.0/8') }
      its(:stdout) { is_expected.to include('masquerade_domains = example.com') }
      its(:stdout) { is_expected.to include('masquerade_classes = envelope_sender header_sender') }
    end

    describe command('postconf -h virtual_alias_maps transport_maps') do
      its(:stdout) { is_expected.to match %r{\A(hash|lmdb):/etc/postfix/virtual\n\1:/etc/postfix/transport\n\z} }
    end

    describe command('postfix check && postmap -s "$(postconf -h virtual_alias_maps)" && postmap -s "$(postconf -h transport_maps)"') do
      its(:exit_status) { is_expected.to eq 0 }
    end

    describe service('postfix') do
      it { is_expected.to be_running }
    end
  end

  context 'with relayhost => direct and mydestination => blank' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PUPPET
          class { 'postfix':
            mta           => true,
            relayhost     => 'direct',
            mydestination => 'blank',
          }
        PUPPET
      end
    end

    describe file('/etc/postfix/main.cf') do
      its(:content) { is_expected.to match %r{^relayhost =\s*$} }
      its(:content) { is_expected.to match %r{^mydestination =\s*$} }
    end

    describe command('postfix check') do
      its(:exit_status) { is_expected.to eq 0 }
    end
  end
end
