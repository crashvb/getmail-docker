FROM crashvb/cron:202612221631@sha256:1f91896ee34aa01a77b330922e6358d37ddd9f5dc7c5d8ceb9680ff955f91750
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:663a13bc37ef2db8d336eabe3b88734d65ac3a5674c539eb116ec18ba4642cc6" \
	org.opencontainers.image.base.name="crashvb/supervisord:202404131826" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="Image containing getmail." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/getmail-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/getmail" \
	org.opencontainers.image.url="https://github.com/crashvb/getmail-docker"

# Install packages, download files ...
RUN docker-apt getmail6

# Configure: getmail
ENV \
	CRONTAB_ENVSUBST_GETMAIL="\${GETMAIL_SCHEDULE} vmail exec /bin/bash -c \". /etc/profile; /usr/local/bin/getmail-wrapper >>/var/log/cron.log 2>&1\"" \
	GETMAIL_CONFIG=/etc/getmail \
	GETMAIL_SCHEDULE="*/15 * * * *" \
	GETMAIL_VGID=5000 \
	GETMAIL_VMAIL=/var/mail \
	GETMAIL_VNAME=vmail \
	GETMAIL_VUID=5000
COPY getmail-* /usr/local/bin/
RUN groupadd --gid="${GETMAIL_VGID}" "${GETMAIL_VNAME}" && \
	useradd --create-home --gid="${GETMAIL_VGID}" --home-dir="/home/${GETMAIL_VNAME}" --shell=/usr/bin/bash --uid="${GETMAIL_VUID}" "${GETMAIL_VNAME}" && \
	ln --symbolic "${GETMAIL_CONFIG}" "/home/${GETMAIL_VNAME}/.getmail"

# Configure: profile
RUN echo "export GETMAIL_CONFIG=\"${GETMAIL_CONFIG}\" GETMAIL_VMAIL=\"${GETMAIL_VMAIL}\"" > /etc/profile.d/getmail.sh && \
	chmod 0755 /etc/profile.d/getmail.sh

# Configure: entrypoint
COPY entrypoint.getmail /etc/entrypoint.d/getmail

VOLUME "${GETMAIL_CONFIG}" "${GETMAIL_VMAIL}"
