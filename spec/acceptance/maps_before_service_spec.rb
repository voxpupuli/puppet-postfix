# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix lookup tables on start' do
  let(:manifest) do
    <<~PUPPET
      class { 'postfix':
        mta       => true,
        relayhost => 'direct',
      }
    PUPPET
  end

  it 'generates the maps before starting postfix' do
    apply_manifest(manifest, catch_failures: true)
    shell('puppet resource service postfix ensure=stopped')
    shell('rm -f /etc/postfix/virtual /etc/postfix/virtual.* /etc/postfix/transport /etc/postfix/transport.*')

    output = apply_manifest(manifest, catch_failures: true).stdout
    started = output.index(%r{Service\[postfix\]/ensure})
    expect(started).not_to be_nil
    expect(output.index('Exec[generate /etc/postfix/virtual.')).to be < started
    expect(output.index('Exec[generate /etc/postfix/transport.')).to be < started
  end

  describe command('postmap -s "$(postconf -h virtual_alias_maps)" && postmap -s "$(postconf -h transport_maps)"') do
    its(:exit_status) { is_expected.to eq 0 }
  end
end
