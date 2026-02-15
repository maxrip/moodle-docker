FROM php:8.4-fpm-alpine

RUN set -ex; \
    \
    apk add --no-cache \
        rsync \
        imagemagick \
        curl \
        git \
        graphicsmagick \
    ; \
    \
    rm /var/spool/cron/crontabs/root; \
    echo '*/1 * * * * php -f /var/www/moodle/admin/cli/cron.php' > /var/spool/cron/crontabs/www-data


RUN apk update && \
    apk upgrade && \
    apk add --no-cache --virtual .build-deps \
        alpine-sdk \
        libxml2-dev \
        freetype-dev \
        libjpeg-turbo-dev \
        libpng-dev \
        libwebp-dev \
        libpq-dev \
        libzip-dev \
        zlib-dev \
        icu-dev \
        autoconf \
    ; \
    \
    docker-php-ext-configure gd --with-freetype --with-jpeg; \
    docker-php-ext-install \
        soap \
        gd \
        intl \
        opcache \
        pdo_pgsql \
        pgsql \
        zip \
        exif \
    ; \
    pecl install \
        APCu \
        redis \
    ; \
    docker-php-ext-enable \
        apcu \
        redis \
    ; \
    \
    runDeps="$( \
        scanelf --needed --nobanner --format '%n#p' --recursive /usr/local/lib/php/extensions \
            | tr ',' '\n' \
            | sort -u \
            | awk 'system("[ -e /usr/local/lib/" $1 " ]") == 0 { next } { print "so:" $1 }' \
    )"; \
    apk add --virtual .moodle-phpext-rundeps $runDeps; \
    apk del .build-deps


RUN { \
        echo 'opcache.enable=1'; \
        echo 'opcache.enable_cli=1'; \
        echo 'opcache.interned_strings_buffer=8'; \
        echo 'opcache.max_accelerated_files=10000'; \
        echo 'opcache.memory_consumption=128'; \
        echo 'opcache.save_comments=1'; \
        echo 'opcache.revalidate_freq=1'; \
    } > /usr/local/etc/php/conf.d/opcache-recommended.ini; \
    \
    chown -R www-data:root /var/www; \
    chmod -R g=u /var/www

VOLUME /var/www/moodle

RUN curl -sS https://getcomposer.org/installer | php && \
    mv composer.phar /usr/local/bin/composer

ENV MOODLE_BRANCH MOODLE_501_STABLE


RUN set -ex; \
    git clone --depth 1 --branch ${MOODLE_BRANCH} https://github.com/moodle/moodle.git /usr/src/moodle; \
    git clone --depth 1 https://github.com/projectestac/moodle-langpacks.git /usr/src/moodle-langpacks;

COPY *.sh /

RUN set -ex; \
    chmod +x /entrypoint.sh /cron.sh;

COPY config/moodle-php.ini /usr/local/etc/php/conf.d/moodle-php.ini


ENTRYPOINT ["/entrypoint.sh"]
CMD ["php-fpm"]

