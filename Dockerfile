# Render "Docker" runtime image for the hosting bot.
# Runs as root on purpose: that is what lets the bot start every hosted bot as its own Linux user.
# If the host ever refuses that, hosting_bot.py falls back by itself (runtime guard + scanner) — nothing breaks.
FROM python:3.12-slim-bookworm

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

RUN apt-get update && apt-get install -y --no-install-recommends \
        nodejs npm git curl ca-certificates ffmpeg bubblewrap gcc procps \
    && rm -rf /var/lib/apt/lists/*

# Same location the bot already uses on Render, so paths match the native runtime.
WORKDIR /opt/render/project/src
COPY hosting_bot.py ./hosting_bot.py

# Interpreters must be usable by the unprivileged per-bot users.
RUN chmod -R a+rX /usr/local /usr/lib /usr/bin 2>/dev/null || true \
    && chmod 755 /opt /opt/render /opt/render/project /opt/render/project/src

EXPOSE 10000
CMD ["python", "hosting_bot.py"]
