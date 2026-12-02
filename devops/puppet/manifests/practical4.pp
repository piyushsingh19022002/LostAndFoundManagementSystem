# Phase F — Practical 4: Puppet Resource Relationships (require, before, notify)

package { ['nginx', 'curl']:
  ensure => installed,
}

# 1. 'require' ordering: child file requires parent directory
file { '/opt/puppet-relationship-lab':
  ensure => directory,
  owner  => 'root',
  group  => 'root',
  mode   => '0755',
}

file { '/opt/puppet-relationship-lab/app.conf':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  content => "# Ordered via require => File['/opt/puppet-relationship-lab']\nrelationship = require\n",
  require => File['/opt/puppet-relationship-lab'],
}

# 2. 'before' ordering: parent directory declared before child file
file { '/opt/puppet-relationship-lab/banner-dir':
  ensure  => directory,
  owner   => 'root',
  group   => 'root',
  mode    => '0755',
  require => File['/opt/puppet-relationship-lab'],
  before  => File['/opt/puppet-relationship-lab/banner-dir/banner.txt'],
}

file { '/opt/puppet-relationship-lab/banner-dir/banner.txt':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  content => "Ordered via before from parent directory\n",
}

# 3. 'notify' refresh: config file notifies Nginx service on change
file { '/var/www/html/notify-demo.html':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  content => "<h1>Practical 4 - notify relationship</h1>\n",
  require => Package['nginx'],
  notify  => Service['nginx'],
}

service { 'nginx':
  ensure     => running,
  provider   => 'debian',
  hasstatus  => true,
  hasrestart => true,
  require    => Package['nginx'],
}
