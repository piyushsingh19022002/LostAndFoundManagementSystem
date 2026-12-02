# Phase F — Practical 4 (Part B): Puppet 'subscribe' relationship
# Separate manifest so 'subscribe' is demonstrated independently from 'notify'.

package { ['nginx', 'curl']:
  ensure => installed,
}

file { '/var/www/html/subscribe-demo.html':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  content => "<h1>Practical 4 - subscribe relationship</h1>\n",
  require => Package['nginx'],
}

service { 'nginx':
  ensure     => running,
  provider   => 'debian',
  hasstatus  => true,
  hasrestart => true,
  require    => Package['nginx'],
  subscribe  => File['/var/www/html/subscribe-demo.html'],
}
