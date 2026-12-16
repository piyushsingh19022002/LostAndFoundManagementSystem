# Main class for the Lost & Found Puppet module
class lostfound (
  String  $app_name        = 'lostandfound',
  String  $environment     = 'container-baseline',
  Integer $frontend_port   = 5173,
  Integer $backend_port    = 5002,
  Integer $mongo_port      = 27017,
  String  $health_endpoint = '/api/lost-items',
  String  $config_dir      = '/opt/lostfound-puppet',
  String  $owner_user      = 'lostfound-svc',
  String  $owner_group     = 'lostfound-svc',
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
    app_name        => $app_name,
    environment     => $environment,
    frontend_port   => $frontend_port,
    backend_port    => $backend_port,
    mongo_port      => $mongo_port,
    health_endpoint => $health_endpoint,
    config_dir      => $config_dir,
    owner_user      => $owner_user,
    owner_group     => $owner_group,
    require         => [Group[$owner_group], User[$owner_user]],
  }
}
