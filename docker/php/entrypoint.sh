#!/bin/sh
set -eu

# return true if specified directory is empty
directory_empty() {
    [ -z "$(ls -A "$1/")" ]
}

run_as() {
  if [ "$(id -u)" = 0 ]; then
    su - www-data -s /bin/sh -c "$1"
  else
    sh -c "$1"
  fi
}


install_moodle(){
    
    run_as "php /var/www/moodle/admin/cli/install.php --agree-license --non-interactive  \
    --wwwroot=${WWWROOT} --dataroot=${DATAROOT} --dbtype=${DBTYPE} --dbhost=${MOODLE_DB_HOST} \
    --dbname=${POSTGRES_DB} --dbuser=${POSTGRES_USER} --dbpass=${POSTGRES_PASSWORD} --dbport=${POSTGRES_PORT} --adminuser=${ADMINUSER} --adminpass=${ADMINPASS} \
    --adminemail=${ADMINEMAIL}  --supportemail=${SUPPORTEMAIL}    \
    --fullname=fullname --shortname=shortname"

    run_as "php /var/www/moodle/admin/cli/cfg.php  --name=sslproxy --set=true"

    sed -i '/^\$CFG->dataroot/a $CFG->xsendfile = '\''X-Accel-Redirect'\'';\n$CFG->xsendfilealiases = array(\n    '\''/dataroot/'\'' => $CFG->dataroot\n);' /var/www/moodle/config.php

}

if [ ! -d "/var/www/moodle/.git" ]; then
    if [ "$(id -u)" = 0 ]; then
      rsync_options="-rlDog --chown www-data:root"
    else
      rsync_options="-rlD"
    fi
    echo "copy moodle src"
    rsync $rsync_options --delete --exclude /config.php /usr/src/moodle/ /var/www/moodle/
    
    chown www-data ${DATAROOT};
    chmod -R 0775 ${DATAROOT};

    echo "Moodle install components"
    run_as 'cd /var/www/moodle && composer install --no-dev --classmap-authoritative'
    install_moodle

    if [ -n "${LANG+x}" ] && [ -n "$LANG" ] && [ "$LANG" != "en" ]; then
        echo "copy moodle lang"
        rsync $rsync_options --delete  /usr/src/moodle-langpacks/${LANG} ${DATAROOT}/lang/
    fi
fi

exec "$@"