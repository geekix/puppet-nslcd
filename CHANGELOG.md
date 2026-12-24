# Change log

All notable changes to this project will be documented in this file.

## 0.6.0 (unreleased)

### Addition

- Add support for Debian 13, Ubuntu 24.04 / 26.04 and RHEL 9 / 10 (RHEL requires the EPEL repository)
- Add support for Puppet 9 (tested with OpenVox 9)
- Add support for stdlib 10, which is required by Puppet 9

## 0.5.0 (2026-12-22)

### Upgrade notes

These two fixes can change the content of an existing `/etc/nslcd.conf` :

- `ldap_uris` is now written in the given order. It used to be sorted alphabetically.
- `ldap_uris` and `ldap_search_base` no longer default to example values (`ldap01.company.com`, `dc=company,dc=com`). When they are not set, `uri` is `ldap:///` and `base` is omitted, as documented.

### Addition

- Add support for Puppet 8
- `ldap_bindpw` accepts the Sensitive type
- Add unit tests, run by GitHub Actions

### Fixed

- Replace the legacy "osfamily" fact with the structured fact. Thanks @virus2500 for the PR (https://github.com/geekix/puppet-nslcd/pull/26)
- Remove the example values from the module Hiera data
- Keep the order of the LDAP servers
- Fix the RedHat name and the Puppet versions in the metadata
- Fix the `config_options` example and the `timelimit` default value in the Readme

## 0.4.4 (2023-11-23)

### Addition

- Add the show_diff parameter and set value to false by default for security reasons. Thanks @MaxHerrmannSVA for the PR (https://github.com/geekix/puppet-nslcd/pull/24)

### Changed

- Update stdlib dependencies and supported Debian versions. Thanks @virus2500 for the PR (https://github.com/geekix/puppet-nslcd/pull/25)

## 0.4.3 (2021-11-07)

### Changed

- Add support for RedHat RHEL in the metadata

## 0.4.2 (2021-11-05)

### Addition

- New parameters (bind_timelimit, timelimit, idle_timelimit, reconnect_sleeptime, reconnect_retrytime)
- New Hiera example files

### Changed

- Documentation reviewed and improved
- ldap_search_base parameter is now optional
- Module converted to the latest version of PDK (2.2.0)

## 0.4.1 (2019-03-11)

### [Related PR : https://github.com/geekix/puppet-nslcd/pull/18]

### Fixed

- Deprecated validate_ functions replaced with parameter data types
- Deprecated anchor pattern replaced with contain function
- Minor whitespace inconsistency in metadata.json

### Changed

- Move default parameters from params.pp to init.pp

## 0.4.0 (2019-03-06)

### Changed

- Add ldap_maps hash to allow for custom map attributes (see "map" parameter in the [nslcd.conf manpage](https://linux.die.net/man/5/nslcd.conf))
