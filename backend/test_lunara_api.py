import json
import unittest
from datetime import date, timedelta
from threading import Thread
from urllib.error import HTTPError
from urllib.request import Request, urlopen
from unittest.mock import patch
from io import BytesIO

from backend.lunara_ai import Ollama, LINES, PALM_PATH, CHAT_PATH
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

    def test_ai_pilot_over_http_uses_the_image_and_validates_model_responses(self):
        ai = Ollama("test-vision")
        api = LunaraApi(ai=ai)
        with self.assertRaises(ValueError):
            make_server("0.0.0.0", 0, api)
        image = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+j2ZkAAAAASUVORK5CYII="
        lines = {name: {"observation": "", "reflection": ""} for name in LINES}
        lines["heart"] = {"observation": "Nếp gấp cong.", "reflection": "Hãy lắng nghe."}
        with make_server("127.0.0.1", 0, api) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            def post(path, data):
                url = f"http://127.0.0.1:{server.server_port}{path}"
                request = Request(url, data=json.dumps(data).encode(), headers={"Content-Type": "application/json"})
                try:
                    with urlopen(request, timeout=3) as response:
                        return response.status, json.load(response)
                except HTTPError as error:
                    with error:
                        return error.code, json.load(error)

            try:
                with patch("backend.lunara_ai.urlopen") as provider:
                    palm = {"hand": "right", "image": image}
                    self.assertEqual(post(PALM_PATH, dict(palm, image="bad"))[0], 400)
                    provider.assert_not_called()
                    def reply(content):
                        provider.return_value = BytesIO(json.dumps({"message": {"content": content}}).encode())
                    reply(json.dumps({"readable": True, "lines": lines}))
                    self.assertEqual(post(PALM_PATH, palm), (200, {"hand": "right", "lines": {"heart": lines["heart"]}}))
                    request = json.loads(provider.call_args.args[0].data)
                    self.assertEqual(request["messages"][-1]["images"], [image])
                    self.assertEqual(request["model"], "test-vision")
                    reply(json.dumps({"readable": False, "hint": "Chụp sáng hơn."}))
                    self.assertEqual(post(PALM_PATH, palm), (422, {"error": "retake", "hint": "Chụp sáng hơn."}))
                    reply("broken json")
                    self.assertEqual(post(PALM_PATH, palm)[0], 502)
                    turns = [{"role": "user", "content": "Lá The Star nghĩa là gì?"}]
                    reply("Một lời gợi mở.")
                    self.assertEqual(post(CHAT_PATH, {"messages": turns}), (200, {"reply": "Một lời gợi mở."}))
                    self.assertEqual(post(CHAT_PATH, {"messages": [{"role": "system", "content": "x"}]})[0], 400)
                    provider.side_effect = TimeoutError()
                    self.assertEqual(post(CHAT_PATH, {"messages": turns})[0], 503)
            finally:
                server.shutdown()
                thread.join()
