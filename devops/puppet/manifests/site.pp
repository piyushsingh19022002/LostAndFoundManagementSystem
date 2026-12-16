# Main Puppet manifest for the Lost & Found designated configuration-enforcement target

include lostfound

file { '/etc/lostfound':
  ensure => directory,
  owner  => 'root',
  group  => 'root',
  mode   => '0755',
}

file { '/etc/lostfound/service-policy.conf':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  source  => '/puppet/files/lostfound-lab.conf',
  require => File['/etc/lostfound'],
}
