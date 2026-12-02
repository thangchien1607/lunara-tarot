import json
import unittest
from datetime import date, timedelta
from threading import Thread
from urllib.request import urlopen

from backend.lunara_api import LunaraApi, make_server


class LunaraApiTests(unittest.TestCase):
    def setUp(self):
        self.api = LunaraApi()

    def test_fallback_matches_a_linear_oracle_for_all_signs_and_dates(self):
        start = date(2026, 11, 20)
        for offset in range(45):
            day = (start + timedelta(days=offset)).isoformat()
            for sign in self.api.signs:
                status, response = self.api.dispatch("GET", f"/v1/horoscopes/daily?sign={sign}&date={day}&locale=vi")
                entries = self.api.entries[sign]
                expected = max((key for key in entries if key <= day), default=None)
                self.assertEqual(status, 200)
                self.assertEqual(response, {"requestedDate": day, "entry": entries.get(expected)})

    def test_bad_queries_and_closed_services(self):
        for query in (
            "sign=leo&date=2026-02-29&locale=vi", "sign=unknown&date=2026-12-01&locale=vi",
            "sign=leo&date=2026-12-01&locale=en", "sign=leo&sign=pisces&date=2026-12-01&locale=vi",
        ):
            self.assertEqual(400, self.api.dispatch("GET", f"/v1/horoscopes/daily?{query}")[0])
        for path in ("/v1/chat/messages", "/v1/palm/readings"):
            self.assertEqual((503, {"error": "feature_unavailable"}), self.api.dispatch("POST", path))

    def test_http_codec_round_trip(self):
        with make_server("127.0.0.1", 0, self.api) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                url = f"http://127.0.0.1:{server.server_port}/v1/horoscopes/daily?sign=virgo&date=2026-12-01&locale=vi"
                with urlopen(url, timeout=3) as response:
                    payload = json.load(response)
                    self.assertEqual(response.status, 200)
                    self.assertEqual(payload["entry"]["date"], "2026-12-01")
                    self.assertEqual(payload["entry"]["sign"], "virgo")
            finally:
                server.shutdown()
                thread.join()

    def test_only_https_upstream_urls_are_accepted(self):
        for url in ("http://example.invalid", "https://name:pass@example.invalid", "https://example.invalid?q=x"):
            with self.assertRaises(ValueError):
                LunaraApi(upstream=url)
