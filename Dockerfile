# syntax=docker/dockerfile:1.7-labs
# ------------------------------------------------------------------------------

ARG FROM_IMAGE
ARG FROM_TAG

# ------------------------------------------------------------------------------
# base stage
# ------------------------------------------------------------------------------
FROM ${FROM_IMAGE}:${FROM_TAG} AS base
LABEL maintainer="Ben McDonald, https://github.com/mebmc/nvim"

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update \
    && apt-get install --no-install-recommends -y \
    build-essential \
    bzip2 \
    ca-certificates \
    curl \
    fd-find \
    fish \
    gettext-base \
    git \
    gzip \
    ripgrep \
    tar \
    unzip \
    zip \
    zstd \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/log/*

ENV MISE_DATA_DIR="/mise"
ENV MISE_CONFIG_DIR="/mise"
ENV MISE_CACHE_DIR="/mise/cache"
ENV MISE_INSTALL_PATH="/usr/local/bin/mise"
ENV PATH="/mise/shims:$PATH"

RUN curl https://mise.run | MISE_INSTALL_PATH=/usr/local/bin/mise sh \
    && rm -rf /tmp/*

RUN mkdir /home/user \
    && echo 'user:x:999:' >> /etc/group \
    && echo 'user:x:999:999::/home/user:/bin/bash' >> /etc/passwd \
    && chown -R user:user /home/user \
    && rm -rf /tmp/*

RUN mkdir /mise \
    && mkdir /mise/cache \
    && mkdir /mise/downloads \
    && mkdir /mise/installs \
    && mkdir /mise/shims \
    && chown -R user:user /mise \
    && chmod -R 2777 /mise

USER user

RUN mise settings add disable_backends asdf

ARG NEOVIM_VERSION
RUN --mount=type=cache,id=mise-cache,uid=999,gid=999,sharing=locked,target=/mise/cache \
    --mount=type=cache,id=mise-downloads,uid=999,gid=999,sharing=locked,target=/mise/downloads \
    echo "Installing neovim ${NEOVIM_VERSION}" \
    && mise use --global neovim@${NEOVIM_VERSION}

ARG TREE_SITTER_VERSION
RUN --mount=type=cache,id=mise-cache,uid=999,gid=999,sharing=locked,target=/mise/cache \
    --mount=type=cache,id=mise-downloads,uid=999,gid=999,sharing=locked,target=/mise/downloads \
    echo "Installing tree-sitter ${TREE_SITTER_VERSION}" \
    && mise use --global aqua:tree-sitter/tree-sitter@${TREE_SITTER_VERSION}

ARG NODE_VERSION
RUN --mount=type=cache,id=mise-cache,uid=999,gid=999,sharing=locked,target=/mise/cache \
    --mount=type=cache,id=mise-downloads,uid=999,gid=999,sharing=locked,target=/mise/downloads \
    echo "Installing node ${NODE_VERSION}" \
    && mise use --global node@${NODE_VERSION}

ARG PYTHON_VERSION
RUN --mount=type=cache,id=mise-cache,uid=999,gid=999,sharing=locked,target=/mise/cache \
    --mount=type=cache,id=mise-downloads,uid=999,gid=999,sharing=locked,target=/mise/downloads \
    echo "Installing python ${PYTHON_VERSION}" \
    && mise use --global python@${PYTHON_VERSION}

ARG UV_VERSION
RUN --mount=type=cache,id=mise-cache,uid=999,gid=999,sharing=locked,target=/mise/cache \
    --mount=type=cache,id=mise-downloads,uid=999,gid=999,sharing=locked,target=/mise/downloads \
    echo "Installing uv ${UV_VERSION}" \
    && mise use --global uv@${UV_VERSION}

# ------------------------------------------------------------------------------
# neovim config
# ------------------------------------------------------------------------------
COPY --chown=user:user \
    --exclude=Dockerfile \
    --exclude=docker-bake.hcl \
    --exclude=justfile \
    --exclude=docker \
    . /home/user/.config/nvim/

# Install plugins at the versions pinned in lazy-lock.json
RUN nvim --headless "+Lazy! restore" +qa

# Install Mason packages and treesitter parsers
RUN --mount=type=bind,source=docker/bootstrap.lua,target=/tmp/bootstrap.lua \
    nvim -u /home/user/.config/nvim/init.lua -l /tmp/bootstrap.lua

VOLUME /builds

WORKDIR /builds

CMD ["nvim"]

# ------------------------------------------------------------------------------
# default stage
# ------------------------------------------------------------------------------
FROM base AS default
