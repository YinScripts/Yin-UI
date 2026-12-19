import hmac
import json
import os
import re
import subprocess
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse, parse_qs

TOKEN = os.environ.get('BACKEND_TOKEN', '')
SLOTS = threading.BoundedSemaphore(1)
VIDEO_ID = re.compile(r'^[A-Za-z0-9_-]{11}$')
MAX_BYTES = 30 * 1024 * 1024

class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def error_json(self, status, code):
        body = json.dumps({'error': code}).encode()
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Cache-Control', 'no-store')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == '/health':
            body = b'{"ok":true}'
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Content-Length', str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        if url.path != '/audio.mp3':
            return self.error_json(404, 'not_found')
        supplied = self.headers.get('Authorization', '')
        if not TOKEN or not hmac.compare_digest(supplied, 'Bearer ' + TOKEN):
            return self.error_json(401, 'unauthorized')
        video = parse_qs(url.query).get('id', [''])[0]
        if not VIDEO_ID.fullmatch(video):
            return self.error_json(400, 'invalid_video_id')
        if not SLOTS.acquire(blocking=False):
            return self.error_json(429, 'busy')
        try:
            with tempfile.TemporaryDirectory(prefix='yin-audio-') as folder:
                output = str(Path(folder) / 'audio.%(ext)s')
                command = ['yt-dlp', '--ignore-config', '--no-playlist', '--no-progress', '--no-warnings', '--no-cache-dir', '--js-runtimes', 'node', '--match-filter', 'duration <= 600 & !is_live', '--max-filesize', '30M', '-f', 'bestaudio', '-x', '--audio-format', 'mp3', '--audio-quality', '5', '-o', output, '--', 'https://www.youtube.com/watch?v=' + video]
                try:
                    result = subprocess.run(command, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True, timeout=150, check=False)
                except subprocess.TimeoutExpired:
                    return self.error_json(504, 'conversion_timeout')
                audio = Path(folder) / 'audio.mp3'
                if result.returncode != 0 or not audio.is_file():
                    diagnostic = re.sub(r'https?://\\S+', '[url]', result.stderr or '')[-1600:]
                    print('conversion_failed:', diagnostic, flush=True)
                    return self.error_json(502, 'audio_unavailable')
                size = audio.stat().st_size
                if size < 100 or size > MAX_BYTES:
                    return self.error_json(413, 'audio_size_invalid')
                self.send_response(200)
                self.send_header('Content-Type', 'audio/mpeg')
                self.send_header('Content-Length', str(size))
                self.send_header('Cache-Control', 'no-store')
                self.send_header('X-Content-Type-Options', 'nosniff')
                self.end_headers()
                with audio.open('rb') as source:
                    while chunk := source.read(65536):
                        self.wfile.write(chunk)
        except (BrokenPipeError, ConnectionResetError):
            pass
        finally:
            SLOTS.release()

if __name__ == '__main__':
    ThreadingHTTPServer(('0.0.0.0', int(os.environ.get('PORT', '10000'))), Handler).serve_forever()
