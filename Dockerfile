# the official image only ships the opencode binary on alpine and runs as root, see:
# https://github.com/anomalyco/opencode/blob/v2.5.1/packages/cli/Dockerfile
# this adds the tools a coding agent needs and an unprivileged user
FROM ghcr.io/anomalyco/opencode:2.5.1

RUN apk add --no-cache bash ca-certificates curl git less openssh-client ripgrep tini

RUN adduser -D -u 1000 -s /bin/bash opencode

# opencode keeps its database, credentials, config and caches below the XDG directories of $HOME
ENV HOME=/home/opencode
ENV SHELL=/bin/bash

USER opencode
WORKDIR /home/opencode

EXPOSE 4096

ENTRYPOINT ["tini", "--", "opencode"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "4096"]
