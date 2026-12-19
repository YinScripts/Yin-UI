FROM node:22-bookworm-slim AS node_runtime
FROM python:3.12-slim-trixie
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg && rm -rf /var/lib/apt/lists/*
COPY --from=node_runtime /usr/local/bin/node /usr/local/bin/node
RUN node --version && pip install --no-cache-dir 'yt-dlp[default]'
WORKDIR /app
COPY server.py .
USER 65534:65534
CMD ["python", "-u", "server.py"]
