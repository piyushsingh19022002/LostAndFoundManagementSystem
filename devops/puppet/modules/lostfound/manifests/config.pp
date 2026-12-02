# Configuration sub-class managing directory, static file, and ERB template
class lostfound::config (
  String  $app_name     = 'lost-and-found',
  String  $environment  = 'local-docker-lab',
  Integer $backend_port = 5002,
  String  $config_dir   = '/opt/lostfound-module',
  String  $owner_user   = 'lostfound-svc',
  String  $owner_group  = 'lostfound-svc',
) {
  file { $config_dir:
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

  file { "${config_dir}/app.conf":
    ensure  => file,
    owner   => $owner_user,
    group   => $owner_group,
    mode    => '0640',
    content => template('lostfound/app.conf.erb'),
    require => File[$config_dir],
  }
}
