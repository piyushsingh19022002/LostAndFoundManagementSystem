# Main class for the Lost & Found Puppet module (Phase F - Practical 5)
class lostfound (
  String  $app_name     = 'lost-and-found',
  String  $environment  = 'local-docker-lab',
  Integer $backend_port = 5002,
  String  $config_dir   = '/opt/lostfound-module',
  String  $owner_user   = 'lostfound-svc',
  String  $owner_group  = 'lostfound-svc',
) {
  group { $owner_group:
    ensure => present,
  }

  user { $owner_user:
    ensure     => present,
    gid        => $owner_group,
    shell      => '/usr/sbin/nologin',
    managehome => false,
    require    => Group[$owner_group],
  }

  class { 'lostfound::config':
    app_name     => $app_name,
    environment  => $environment,
    backend_port => $backend_port,
    config_dir   => $config_dir,
    owner_user   => $owner_user,
    owner_group  => $owner_group,
    require      => [Group[$owner_group], User[$owner_user]],
  }
}
