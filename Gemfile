source ENV['GEM_SOURCE'] || 'https://rubygems.org'

def location_for(place_or_version, fake_version = nil)
  git_url_regex = %r{\A(?<url>(https?|git)[:@][^#]*)(#(?<branch>.*))?}
  file_url_regex = %r{\Afile:\/\/(?<path>.*)}

  if place_or_version && (git_url = place_or_version.match(git_url_regex))
    [fake_version, { git: git_url[:url], branch: git_url[:branch], require: false }].compact
  elsif place_or_version && (file_url = place_or_version.match(file_url_regex))
    ['>= 0', { path: File.expand_path(file_url[:path]), require: false }]
  else
    [place_or_version, { require: false }]
  end
end

# Puppet 9 is not published on rubygems.org: set PUPPET_GEM_NAME to 'openvox' to test it
puppet_gem = ENV['PUPPET_GEM_NAME'] || 'puppet'

group :development do
  if puppet_gem == 'openvox'
    # The puppetlabs tools depend on the puppet gem, which conflicts with openvox
    gem 'voxpupuli-test', '~> 15.0',                 require: false
  else
    gem 'metadata-json-lint', '>= 3.0', '< 5.0',     require: false
    gem 'puppetlabs_spec_helper', '>= 6.0', '< 9.0', require: false
    gem 'rspec-puppet-facts', '>= 2.0', '< 6.0',     require: false
  end
end

puppet_version = ENV['PUPPET_GEM_VERSION']
facter_version = ENV['FACTER_GEM_VERSION']
hiera_version = ENV['HIERA_GEM_VERSION']

gems = {}

gems[puppet_gem] = location_for(puppet_version)

# If facter or hiera versions have been specified via the environment
# variables

gems['facter'] = location_for(facter_version) if facter_version
gems['hiera'] = location_for(hiera_version) if hiera_version

gems.each do |gem_name, gem_params|
  gem gem_name, *gem_params
end

# Evaluate Gemfile.local and ~/.gemfile if they exist
extra_gemfiles = [
  "#{__FILE__}.local",
  File.join(Dir.home, '.gemfile'),
]

extra_gemfiles.each do |gemfile|
  if File.file?(gemfile) && File.readable?(gemfile)
    eval(File.read(gemfile), binding)
  end
end
# vim: syntax=ruby
