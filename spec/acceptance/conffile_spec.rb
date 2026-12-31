# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::conffile' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        include postfix
        postfix::conffile { 'ldap-aliases.cf':
          options => {
            'server_host'  => 'ldap.example.com',
            'search_base'  => 'dc=example,dc=com',
            'query_filter' => 'mail=%s',
          },
        }
      PUPPET
    end
  end

  describe file('/etc/postfix/ldap-aliases.cf') do
    it { is_expected.to be_file }
    it { is_expected.to be_mode 640 }
    it { is_expected.to be_grouped_into 'postfix' }
    its(:content) { is_expected.to include("query_filter = mail=%s\nsearch_base = dc=example,dc=com\nserver_host = ldap.example.com\n") }
  end
end
