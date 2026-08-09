FROM node:22-bookworm-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates git \
  && rm -rf /var/lib/apt/lists/* \
  && mkdir -p /opt/scaffold-cli/shadcn-template/src /workspace /tmp/npm-cache \
  && chown node:node /workspace \
  && chmod 1777 /tmp/npm-cache

COPY scaffold.sh scaffold-frontend.sh electronMain.cjs /opt/scaffold-cli/
COPY shadcn-template/src/ /opt/scaffold-cli/shadcn-template/src/

RUN chmod +x /opt/scaffold-cli/scaffold.sh /opt/scaffold-cli/scaffold-frontend.sh

ENV SCAFFOLD_CONTAINER=true \
  npm_config_cache=/tmp/npm-cache

USER node
WORKDIR /workspace

ENTRYPOINT ["/opt/scaffold-cli/scaffold.sh"]