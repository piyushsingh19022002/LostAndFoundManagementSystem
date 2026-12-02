FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      nagios4 \
      nagios4-cgi \
      monitoring-plugins-basic \
      apache2 \
      apache2-utils \
      iputils-ping \
      curl \
      ca-certificates && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Enable required Apache modules, grant www-data access to Nagios state, and enforce Basic Auth
RUN usermod -aG nagios www-data && \
    a2enmod cgi rewrite authn_file authz_user && \
    sed -i '/Require ip/d; /Require all/d; /AuthDigest/d; /AuthType[[:space:]]*Digest/d; /AuthName[[:space:]]*"Nagios4"/d; /AuthUserFile[[:space:]]*"\/etc\/nagios4\/htdigest.users"/d; /AuthGroupFile/d' /etc/apache2/conf-available/nagios4-cgi.conf && \
    printf '<DirectoryMatch (/usr/share/nagios4/htdocs|/usr/lib/cgi-bin/nagios4|/etc/nagios4/stylesheets)>\n  AuthType Basic\n  AuthName "Nagios Core"\n  AuthUserFile /etc/nagios4/htpasswd.users\n  Require valid-user\n</DirectoryMatch>\n' > /etc/apache2/conf-available/nagios4-auth.conf && \
    a2enconf nagios4-auth && \
    sed -i 's/^use_authentication=.*/use_authentication=1/' /etc/nagios4/cgi.cfg && \
    sed -i 's/^authorized_for_system_information=.*/authorized_for_system_information=*/' /etc/nagios4/cgi.cfg && \
    sed -i 's/^authorized_for_configuration_information=.*/authorized_for_configuration_information=*/' /etc/nagios4/cgi.cfg && \
    sed -i 's/^authorized_for_system_commands=.*/authorized_for_system_commands=*/' /etc/nagios4/cgi.cfg && \
    sed -i 's/^authorized_for_all_services=.*/authorized_for_all_services=*/' /etc/nagios4/cgi.cfg && \
    sed -i 's/^authorized_for_all_hosts=.*/authorized_for_all_hosts=*/' /etc/nagios4/cgi.cfg && \
    sed -i 's/^authorized_for_all_service_commands=.*/authorized_for_all_service_commands=*/' /etc/nagios4/cgi.cfg && \
    sed -i 's/^authorized_for_all_host_commands=.*/authorized_for_all_host_commands=*/' /etc/nagios4/cgi.cfg

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
