# Phase F — Practical 3: Puppet Service Management (Nginx via debian SysV provider)

package { ['nginx', 'curl']:
  ensure => installed,
}

file { '/var/www/html/index.html':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  content => "<h1>Lost & Found DevOps Lab - Practical 3 (Puppet + Nginx)</h1>\n",
  require => Package['nginx'],
  notify  => Service['nginx'],
}

service { 'nginx':
  ensure     => running,
  enable     => true,
  provider   => 'debian',
  hasstatus  => true,
  hasrestart => true,
  require    => Package['nginx'],
}
