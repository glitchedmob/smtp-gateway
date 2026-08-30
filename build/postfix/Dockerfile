FROM debian:13-slim

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -y \
        ca-certificates \
        postfix \
    && rm -rf /var/lib/apt/lists/*

COPY build/postfix/main.cf /etc/postfix/main.cf
RUN postfix check

EXPOSE 25
STOPSIGNAL SIGTERM
CMD ["postfix", "start-fg"]
