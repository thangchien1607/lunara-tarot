"""Lunara's mobile HTTP API. Run with python -m backend.lunara_api."""

import argparse
import json
import os
from bisect import bisect_right
from datetime import date
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import URLError
from urllib.parse import parse_qs, urlencode, urlsplit
from urllib.request import Request, urlopen

from backend.lunara_ai import LIMITS, Ollama

CATALOG = Path(__file__).resolve().parents[1] / "assets" / "data" / "catalog.json"
JSON_LIMIT = 32_768


def valid_day(value):
    try:
        day = date.fromisoformat(value)
        return day.isoformat() == value and 1900 <= day.year <= 2100
    except (TypeError, ValueError):
        return False


def published(entry, sign, day, locale):
    return (
        isinstance(entry, dict)
        and entry.get("publishState") == "published"
        and (entry.get("sign"), entry.get("date"), entry.get("locale")) == (sign, day, locale)
        and isinstance(entry.get("message"), str) and bool(entry["message"].strip())
        and isinstance(entry.get("advice"), str)
    )


class LunaraApi:
    def __init__(self, catalog=CATALOG, upstream=None, ai=None):
        self.ai = ai
        if upstream:
            url = urlsplit(upstream)
            if url.scheme != "https" or not url.netloc or url.username or url.password or url.query or url.fragment:
                raise ValueError("LUNARA_HOROSCOPE_UPSTREAM must be a plain HTTPS endpoint")
        self.upstream = upstream
        astrology = json.loads(catalog.read_text(encoding="utf-8"))["astrology"]
        self.signs = {sign["id"] for sign in astrology["signs"]}
        self.entries = {
            sign: {
                day: row[sign] for day, row in sorted(astrology["dailyHoroscopes"].items())
                if valid_day(day) and published(row.get(sign), sign, day, "vi")
            }
            for sign in self.signs
        }
        self.dates = {sign: list(entries) for sign, entries in self.entries.items()}

    def _request_upstream(self, sign, day, locale):
        if not self.upstream:
            return None
        request = Request(
            f"{self.upstream}?{urlencode({'sign': sign, 'date': day, 'locale': locale})}",
            headers={"Accept": "application/json"},
        )
        try:
            with urlopen(request, timeout=3) as response:
                if urlsplit(response.geturl()).scheme != "https":
                    return None
                raw = response.read(JSON_LIMIT + 1)
            if len(raw) > JSON_LIMIT:
                return None
            entry = json.loads(raw)
            if published(entry, sign, day, locale):
                return entry
        except (URLError, TimeoutError, ValueError, OSError):
            pass
        return None

    def dispatch(self, method, target, body=None):
        url = urlsplit(target)
        if method == "GET" and url.path == "/health":
            return 200, {"status": "ok"}
        if url.path in LIMITS and method == "POST":
            return self.ai.handle(url.path, body) if self.ai else (503, {"error": "feature_unavailable"})
        if url.path != "/v1/horoscopes/daily" or method != "GET":
            return 404, {"error": "not_found"}

        params = parse_qs(url.query, keep_blank_values=True, max_num_fields=8)
        if set(params) != {"sign", "date", "locale"} or any(len(v) != 1 for v in params.values()):
            return 400, {"error": "invalid_request"}
        sign, day, locale = (params[key][0] for key in ("sign", "date", "locale"))
        if sign not in self.signs or not valid_day(day) or locale != "vi":
            return 400, {"error": "invalid_request"}

        entries = self.entries[sign]
        entry = entries.get(day) or self._request_upstream(sign, day, locale)
        if entry is None:
            ordered = self.dates[sign]
            index = bisect_right(ordered, day)
            entry = entries[ordered[index - 1]] if index else None
        return 200, {"requestedDate": day, "entry": entry}


def make_server(host, port, api):
    if api.ai and host != "127.0.0.1":
        raise ValueError("The private AI pilot must bind to 127.0.0.1")

    class Handler(BaseHTTPRequestHandler):
        timeout = 15

        def handle_request(self):
            path = urlsplit(self.path).path
            if self.command == "POST" and path in LIMITS and api.ai:
                if self.headers.get_content_type() != "application/json":
                    return 415, {"error": "expected_json"}
                length = int(self.headers.get("Content-Length", "0"))
                if not 0 < length <= LIMITS[path]:
                    return 413, {"error": "invalid_length"}
                return api.dispatch("POST", path, json.loads(self.rfile.read(length)))
            return api.dispatch(self.command, self.path)

        def respond(self):
            try:
                status, body = self.handle_request()
            except (ValueError, RecursionError):
                status, body = 400, {"error": "invalid_request"}
            payload = json.dumps(body, ensure_ascii=False).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(payload)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(payload)

        do_GET = respond
        do_POST = respond

        def log_request(self, code="-", size="-"):
            self.log_message("%s %s", self.command, code)

    return ThreadingHTTPServer((host, port), Handler)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()
    model = os.getenv("LUNARA_OLLAMA_MODEL", "").strip()
    api = LunaraApi(upstream=os.getenv("LUNARA_HOROSCOPE_UPSTREAM"), ai=Ollama(model) if model else None)
    with make_server(args.host, args.port, api) as server:
        print(f"Lunara API listening on {server.server_address[0]}:{server.server_address[1]}", flush=True)
        server.serve_forever()
