# frozen_string_literal: true

require 'spec_helper'

describe 'nslcd' do
  # Structured facts only: Puppet 8 does not send the legacy ones by default.
  def self.os_facts(family, name, release)
    { os: { 'family' => family, 'name' => name, 'release' => { 'major' => release, 'full' => release } } }
  end

  let(:conf) { '/etc/nslcd.conf' }

  {
    'Debian 12'    => [os_facts('Debian', 'Debian', '12'), 'nslcd', 'nslcd', 'nslcd', '0640'],
    'Debian 13'    => [os_facts('Debian', 'Debian', '13'), 'nslcd', 'nslcd', 'nslcd', '0640'],
    'Ubuntu 22.04' => [os_facts('Debian', 'Ubuntu', '22.04'), 'nslcd', 'nslcd', 'nslcd', '0640'],
    'Ubuntu 26.04' => [os_facts('Debian', 'Ubuntu', '26.04'), 'nslcd', 'nslcd', 'nslcd', '0640'],
    'RedHat 8'     => [os_facts('RedHat', 'RedHat', '8'), 'nss-pam-ldapd', 'ldap', 'root', '0600'],
    'RedHat 10'    => [os_facts('RedHat', 'RedHat', '10'), 'nss-pam-ldapd', 'ldap', 'root', '0600'],
  }.each do |os, (facts, package, gid, group, mode)|
    context "on #{os} with default parameters" do
      let(:facts) { facts }

      it { is_expected.to compile.with_all_deps }
      it { is_expected.to contain_package(package).with_ensure('present') }
      it { is_expected.to contain_service('nslcd').with(ensure: 'running', enable: true) }
      it { is_expected.to contain_file(conf).with(owner: 'root', group: group, mode: mode, show_diff: false) }
      it { is_expected.to contain_file(conf).with_content(%r{^gid #{gid}$}) }
      it { is_expected.to contain_class('nslcd::install').that_comes_before('Class[nslcd::config]') }
      it { is_expected.to contain_class('nslcd::config').that_notifies('Class[nslcd::service]') }

      it 'does not write example values' do
        is_expected.to contain_file(conf)
          .with_content(%r{^uri ldap:///$})
          .without_content(%r{^base })
          .without_content(%r{company})
      end
    end
  end

  context 'on an unsupported OS' do
    let(:facts) { self.class.os_facts('Suse', 'SLES', '15') }

    it { is_expected.to compile.and_raise_error(%r{not supported on an Suse based system}) }
  end

  context 'with custom parameters' do
    let(:facts) { self.class.os_facts('Debian', 'Debian', '12') }

    context 'with several LDAP servers' do
      let(:params) { { ldap_uris: ['ldap://zz-primary', 'ldap://aa-backup'] } }

      it { is_expected.to contain_file(conf).with_content(%r{^uri ldap://zz-primary ldap://aa-backup$}) }
    end

    context 'with a plain bind password' do
      let(:params) { { ldap_binddn: 'cn=x', ldap_bindpw: 's3cret' } }

      it { is_expected.to contain_file(conf).with_content(%r{^binddn cn=x\nbindpw s3cret$}) }

      it 'does not mark the content as sensitive' do
        expect(catalogue.resource('file', conf).sensitive_parameters).not_to include(:content)
      end
    end

    context 'with a sensitive bind password' do
      let(:params) { { ldap_binddn: 'cn=x', ldap_bindpw: sensitive('s3cret') } }

      it { is_expected.to compile.with_all_deps }

      it 'writes the clear password to the config file' do
        expect(catalogue.resource('file', conf)[:content]).to match(%r{^binddn cn=x\nbindpw s3cret$})
      end

      it 'marks the content and the password as sensitive' do
        expect(catalogue.resource('file', conf).sensitive_parameters).to include(:content)
        expect(catalogue.resource('class', 'nslcd').sensitive_parameters).to include(:ldap_bindpw)
      end
    end

    context 'with filters, maps and extra options' do
      let(:params) do
        {
          ldap_filters: { 'passwd' => '(uid=*)' },
          ldap_maps: { 'passwd' => { 'homeDirectory' => '"/home/$uid"' } },
          config_options: { 'threads' => '10', 'nss_initgroups_ignoreusers' => ['root', 'daemon'] },
        }
      end

      it { is_expected.to contain_file(conf).with_content(%r{^filter passwd \(uid=\*\)$}) }
      it { is_expected.to contain_file(conf).with_content(%r{^map passwd homeDirectory "/home/\$uid"$}) }
      it { is_expected.to contain_file(conf).with_content(%r{^threads 10$}) }
      it { is_expected.to contain_file(conf).with_content(%r{^nss_initgroups_ignoreusers root\nnss_initgroups_ignoreusers daemon$}) }
    end

    context 'when the package and the service are not managed' do
      let(:params) { { package_manage: false, service_manage: false } }

      it { is_expected.not_to contain_package('nslcd') }
      it { is_expected.not_to contain_service('nslcd') }
    end
  end
end
