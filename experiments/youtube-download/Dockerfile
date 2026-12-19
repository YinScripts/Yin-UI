FROM python:3.12-slim-trixie
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg nodejs && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir 'yt-dlp[default]'
WORKDIR /app
COPY server.py .
USER 65534:65534
CMD ["python", "-u", "server.py"]
