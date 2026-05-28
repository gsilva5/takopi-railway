FROM ghcr.io/astral-sh/uv:python3.14-bookworm

# System deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    nodejs npm git curl cron gh openssl && rm -rf /var/lib/apt/lists/*

# Install ngrok via apt (GPG-signed, no manual SHA pinning needed)
RUN curl -fsSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc | \
    gpg --dearmor -o /etc/apt/keyrings/ngrok.gpg && \
    echo "deb [signed-by=/etc/apt/keyrings/ngrok.gpg] https://ngrok-agent.s3.amazonaws.com buster main" | \
    tee /etc/apt/sources.list.d/ngrok.list && \
    apt-get update && apt-get install -y --no-install-recommends ngrok && \
    rm -rf /var/lib/apt/lists/* && \
    ngrok version

# Install engine CLIs
RUN npm install -g @anthropic-ai/claude-code @openai/codex

# Install takopi with upstream Telegram local-link handling fixes
RUN uv tool install git+https://github.com/asianviking/takopi.git@v0.23.4

# Persistent data mount point
WORKDIR /data

COPY docker-entrypoint.sh /usr/local/bin/
COPY refresh-github-token.sh /usr/local/bin/
COPY github-token-daemon.sh /usr/local/bin/
COPY github-token /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/refresh-github-token.sh /usr/local/bin/github-token-daemon.sh /usr/local/bin/github-token

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["takopi"]
