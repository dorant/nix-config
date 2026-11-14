# Image for the containerised Claude Code CLI.
#
# CLAUDE.md and skills are NOT baked in: they are mounted read-only at runtime
# from the nix-config flake (see home/modules/agents), so editing a rule does
# not require an image rebuild and the same rules reach every agent.
#
# Multi-arch: Docker sets TARGETARCH automatically (amd64 on x86_64, arm64 on
# Apple Silicon). All binary downloads select the matching variant so the image
# runs natively on both platforms without Rosetta emulation.
#
# Build:
#   docker build -t claude:latest --build-arg CLAUDE_VERSION=<version> \
#     containers/claude/
#
# Run via the `claude` wrapper that home-manager installs, not by hand.

FROM debian:bookworm-slim

# Docker populates TARGETARCH automatically: "amd64" or "arm64".
ARG TARGETARCH
ARG NODE_VERSION=22.11.0
ARG CLAUDE_VERSION

# A Debian base rather than a Nix-built image on purpose: an agent installs and
# runs things that were not declared up front, which needs the FHS layout
# (/usr/bin/env, the glibc loader, /etc/ssl/certs) that a store-only image
# lacks.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    bash git grep file curl build-essential strace \
    jq wget shellcheck \
    ca-certificates \
    && \
    rm -rf /var/lib/apt/lists/*

# Node.js. The tarball uses "x64" where Docker uses "amd64"; arm64 matches.
RUN case "$TARGETARCH" in \
      amd64) _arch="x64" ;; \
      arm64) _arch="arm64" ;; \
    esac \
    && curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${_arch}.tar.gz" \
      | tar -xz -C /usr/local --strip-components=1 \
    && node --version \
    && npm --version

# kubectl — uses amd64/arm64 directly.
ARG KUBECTL_VERSION=v1.31.4
RUN curl -fsSLo /usr/local/bin/kubectl \
      "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl" \
    && chmod 0755 /usr/local/bin/kubectl \
    && kubectl version --client

# kind — uses linux-amd64/linux-arm64.
ARG KIND_VERSION=v0.24.0
RUN curl -fsSLo /usr/local/bin/kind \
      "https://github.com/kubernetes-sigs/kind/releases/download/${KIND_VERSION}/kind-linux-${TARGETARCH}" \
    && chmod 0755 /usr/local/bin/kind \
    && kind version

# Docker CLI (client only). Uses x86_64/aarch64 rather than amd64/arm64.
ARG DOCKER_CLI_VERSION=27.3.1
RUN case "$TARGETARCH" in \
      amd64) _arch="x86_64" ;; \
      arm64) _arch="aarch64" ;; \
    esac \
    && curl -fsSL "https://download.docker.com/linux/static/stable/${_arch}/docker-${DOCKER_CLI_VERSION}.tgz" \
      | tar -xz -C /tmp \
    && mv /tmp/docker/docker /usr/local/bin/docker \
    && rm -rf /tmp/docker \
    && chmod 0755 /usr/local/bin/docker \
    && docker --version

# Buildx — uses linux-amd64/linux-arm64.
ARG BUILDX_VERSION=v0.17.1
RUN mkdir -p /usr/local/libexec/docker/cli-plugins \
    && curl -fsSLo /usr/local/libexec/docker/cli-plugins/docker-buildx \
      "https://github.com/docker/buildx/releases/download/${BUILDX_VERSION}/buildx-${BUILDX_VERSION}.linux-${TARGETARCH}" \
    && chmod 0755 /usr/local/libexec/docker/cli-plugins/docker-buildx \
    && docker buildx version

# Go — uses linux-amd64/linux-arm64.
ARG GO_VERSION=1.26.2
RUN curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${TARGETARCH}.tar.gz" \
      | tar -C /usr/local -xz \
    && /usr/local/go/bin/go version

# Helm — uses linux-amd64/linux-arm64.
ARG HELM_VERSION=v3.16.3
RUN curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-${TARGETARCH}.tar.gz" \
      | tar -xz -C /tmp \
    && mv /tmp/linux-${TARGETARCH}/helm /usr/local/bin/helm \
    && rm -rf /tmp/linux-${TARGETARCH} \
    && chmod 0755 /usr/local/bin/helm \
    && helm version

# GitHub CLI — uses linux_amd64/linux_arm64 (underscore separator).
ARG GH_VERSION=2.63.2
RUN curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_${TARGETARCH}.tar.gz" \
      | tar -xz -C /tmp \
    && mv "/tmp/gh_${GH_VERSION}_linux_${TARGETARCH}/bin/gh" /usr/local/bin/gh \
    && rm -rf "/tmp/gh_${GH_VERSION}_linux_${TARGETARCH}" \
    && chmod 0755 /usr/local/bin/gh \
    && gh --version

# Claude Code, installed globally so `claude` is on PATH for every user.
# Pass --build-arg CLAUDE_VERSION=<x.y.z> to pin; omit for latest.
RUN if [ -n "${CLAUDE_VERSION}" ]; then \
      npm install -g @anthropic-ai/claude-code@${CLAUDE_VERSION}; \
    else \
      npm install -g @anthropic-ai/claude-code; \
    fi \
    && claude --version

ENV PATH="/home/user/.local/bin:/usr/local/go/bin:/home/user/go/bin:${PATH}"

# uid 1000 to match the host user, so files written into the mounted project
# are owned correctly.
RUN useradd -m -u 1000 user

# Mount points for the config the wrapper supplies, created up front so the
# read-only mounts land on an existing path owned by the right user.
RUN mkdir -p /home/user/.claude/projects \
    && chown -R user:user /home/user/.claude

USER user
WORKDIR /home/user

ENTRYPOINT ["claude"]
