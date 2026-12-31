# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'postfix::map' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        include postfix
        postfix::map { 'sender_access':
          type    => $postfix::lookup_table_type,
          content => "spammer@example.com REJECT\\n",
        }
        postfix::map { 'header_checks':
          type    => 'regexp',
          content => "/^Subject: .*viagra/ REJECT\\n",
        }
        postfix::config {
          'smtpd_sender_restrictions': value => "check_sender_access ${postfix::lookup_table_type}:/etc/postfix/sender_access";
          'header_checks':             value => 'regexp:/etc/postfix/header_checks';
        }
      PUPPET
    end
  end

  describe command('postmap -q spammer@example.com "$(postconf -h smtpd_sender_restrictions | cut -d" " -f2)"') do
    its(:stdout) { is_expected.to eq "REJECT\n" }
  end

  describe command('postmap -q "Subject: cheap viagra" regexp:/etc/postfix/header_checks') do
    its(:exit_status) { is_expected.to eq 0 }
    its(:stdout) { is_expected.to eq "REJECT\n" }
  end

  describe command('postfix check') do
    its(:exit_status) { is_expected.to eq 0 }
  end

  context 'with ensure => absent' do
    it_behaves_like 'an idempotent resource' do
      let(:manifest) do
        <<~PUPPET
          include postfix
          postfix::config {
            'smtpd_sender_restrictions': ensure => absent;
          }
          postfix::map { 'sender_access':
            ensure => absent,
            type   => $postfix::lookup_table_type,
          }
        PUPPET
      end
    end

    describe command('ls /etc/postfix/sender_access*') do
      its(:exit_status) { is_expected.not_to eq 0 }
    end
  end
end
