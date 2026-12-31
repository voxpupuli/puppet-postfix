# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::mailalias' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        class { 'postfix':
          root_mail_recipient => 'admin@example.com',
        }
        postfix::mailalias { 'webmaster':
          recipient => ['root', 'admin@example.com'],
        }
      PUPPET
    end
  end

  describe command('postalias -q root "$(postconf -h alias_maps)"') do
    its(:stdout) { is_expected.to eq "admin@example.com\n" }
  end

  describe command('postalias -q webmaster "$(postconf -h alias_maps)"') do
    its(:stdout) { is_expected.to eq "root, admin@example.com\n" }
  end
end
