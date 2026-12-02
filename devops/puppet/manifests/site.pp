# Phase F: Minimal Puppet manifest managing /etc/lostfound-lab/ and lab.conf

file { '/etc/lostfound-lab':
  ensure => directory,
  owner  => 'root',
  group  => 'root',
  mode   => '0755',
}

file { '/etc/lostfound-lab/lab.conf':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  source  => '/puppet/files/lostfound-lab.conf',
  require => File['/etc/lostfound-lab'],
}
