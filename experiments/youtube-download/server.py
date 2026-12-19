import hmac
import json
import os
import re
import tempfile
import threading
import time
import io
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlparse, parse_qs
from urllib.request import Request, build_opener, HTTPRedirectHandler

TOKEN = os.environ.get('BACKEND_TOKEN', '')
SLOTS = threading.BoundedSemaphore(1)
VIDEO_ID = re.compile(r'^[A-Za-z0-9_-]{11}$')
MAX_BYTES = 30 * 1024 * 1024
SAMPLECUT_API = 'https://api.samplecut.app/v1/downloads'

class NoRedirects(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None

def extract_audio(video, path, opener=None):
    opener = opener or build_opener(NoRedirects())
    payload = json.dumps({'url': 'https://www.youtube.com/watch?v=' + video,
                          'format': 'mp3', 'response': 'file'}).encode()
    req = Request(SAMPLECUT_API, data=payload, method='POST',
                  headers={'Content-Type': 'application/json', 'X-Client-Name': 'Yin-UI'})
    for attempt in range(3):
        try:
            response = opener.open(req, timeout=220)
            break
        except HTTPError as error:
            payload = error.read(4096)
            try:
                details = json.loads(payload).get('error', {})
            except (ValueError, AttributeError):
                details = {}
            retry_header = error.headers.get('Retry-After', '')
            delay = int(retry_header) if retry_header.isdigit() else 0
            if details.get('code') == 'busy' and details.get('retryable') is True and 0 < delay <= 20 and attempt < 2:
                time.sleep(delay)
                continue
            raise HTTPError(error.url, error.code, error.reason, error.headers, io.BytesIO(payload)) from None
    with response:
        content_type = response.headers.get('Content-Type', '').split(';')[0].strip().lower()
        if response.status != 200 or content_type not in ('audio/mpeg', 'audio/mp3'):
            raise ValueError('invalid_provider_response')
        written = 0
        with path.open('wb') as file:
            while True:
                chunk = response.read(65536)
                if not chunk:
                    break
                written += len(chunk)
                if written > MAX_BYTES:
                    raise ValueError('audio_too_large')
                file.write(chunk)
    with path.open('rb') as file:
        prefix = file.read(3)
    if written < 100 or not (prefix == b'ID3' or (len(prefix) >= 2 and prefix[0] == 255 and prefix[1] >= 224)):
        raise ValueError('invalid_audio')
    return written

class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def error_json(self, status, code, retry_after=None):
        body = json.dumps({'error': code}).encode()
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Cache-Control', 'no-store')
        self.send_header('Content-Length', str(len(body)))
        if retry_after and retry_after.isdigit():
            self.send_header('Retry-After', retry_after)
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
        if not TOKEN or not hmac.compare_digest(supplied.encode(), ('Bearer ' + TOKEN).encode()):
            return self.error_json(401, 'unauthorized')
        video = parse_qs(url.query).get('id', [''])[0]
        if not VIDEO_ID.fullmatch(video):
            return self.error_json(400, 'invalid_video_id')
        if not SLOTS.acquire(blocking=False):
            return self.error_json(429, 'busy')
        try:
            with tempfile.TemporaryDirectory(prefix='yin-audio-') as folder:
                audio = Path(folder) / 'audio.mp3'
                try:
                    size = extract_audio(video, audio)
                except HTTPError as error:
                    code = 'provider_error'
                    try:
                        data = json.loads(error.read(4096))
                        code = str(data.get('error', {}).get('code', code))
                        if not re.fullmatch(r'[a-z_]{1,60}', code):
                            code = 'provider_error'
                    except (ValueError, TypeError, AttributeError):
                        pass
                    print('samplecut_failed:', error.code, code, flush=True)
                    return self.error_json(429 if error.code == 429 else 502, code, error.headers.get('Retry-After'))
                except (URLError, TimeoutError, OSError, ValueError) as error:
                    print('samplecut_failed:', type(error).__name__, str(error)[:120], flush=True)
                    return self.error_json(502, 'audio_unavailable')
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

