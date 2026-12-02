# Phase F — Practical 2: Puppet Resources and Manifests
# Demonstrates: package, group, user, and file resources with require dependencies

package { 'tree':
  ensure => installed,
}

group { 'devops-lab':
  ensure => present,
}

user { 'devops-user':
  ensure     => present,
  gid        => 'devops-lab',
  shell      => '/bin/bash',
  managehome => false,
  comment    => 'Lost & Found DevOps Lab User',
  require    => Group['devops-lab'],
}

file { '/opt/devops-lab':
  ensure  => directory,
  owner   => 'devops-user',
  group   => 'devops-lab',
  mode    => '0750',
  require => [Group['devops-lab'], User['devops-user']],
}

file { '/opt/devops-lab/config.conf':
  ensure  => file,
  owner   => 'devops-user',
  group   => 'devops-lab',
  mode    => '0640',
  content => "# Managed by Puppet (Phase F - Practical 2)\nlab_name = lost-and-found-devops\nmanaged_user = devops-user\nmanaged_group = devops-lab\npackage_tool = tree\n",
  require => File['/opt/devops-lab'],
}
