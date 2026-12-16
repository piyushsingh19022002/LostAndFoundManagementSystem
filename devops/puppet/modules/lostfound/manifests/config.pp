# Configuration sub-class enforcing Lost & Found directory layout and service baseline
class lostfound::config (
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
  file { [$config_dir, "${config_dir}/config", "${config_dir}/logs"]:
    ensure => directory,
    owner  => $owner_user,
    group  => $owner_group,
    mode   => '0750',
  }

  file { "${config_dir}/module-info.txt":
    ensure  => file,
    owner   => $owner_user,
    group   => $owner_group,
    mode    => '0644',
    source  => 'puppet:///modules/lostfound/module-info.txt',
    require => File[$config_dir],
  }

  file { "${config_dir}/config/service-baseline.conf":
    ensure  => file,
    owner   => $owner_user,
    group   => $owner_group,
    mode    => '0640',
    content => template('lostfound/app.conf.erb'),
    require => File["${config_dir}/config"],
  }
}
