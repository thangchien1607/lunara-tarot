"""Private, loopback-only Ollama integration. Requests stay in memory."""

import base64
import json
from threading import BoundedSemaphore
from urllib.error import URLError
from urllib.request import Request, urlopen

PALM_PATH = "/v1/palm/readings"
CHAT_PATH = "/v1/chat/messages"
MAX_IMAGE = 4 * 1024 * 1024
LIMITS = {PALM_PATH: 4 * ((MAX_IMAGE + 2) // 3) + 256, CHAT_PATH: 65536}
LINES = ("heart", "head", "life", "fate")
STRING = {"type": "string"}


def object_schema(fields):
    return {"type": "object", "properties": fields, "required": list(fields), "additionalProperties": False}


LINE_SCHEMA = object_schema({"observation": STRING, "reflection": STRING})
PALM_SCHEMA = object_schema({
    "readable": {"type": "boolean"}, "hint": STRING,
    "lines": object_schema({name: LINE_SCHEMA for name in LINES}),
})


def text_field(value, limit):
    return isinstance(value, str) and 0 < len(value.strip()) <= limit


class Ollama:
    def __init__(self, model):
        self.model = model
        self.slots = BoundedSemaphore(2)

    def generate(self, messages, schema=None):
        payload = {"model": self.model, "messages": messages, "stream": False,
                   "options": {"num_predict": 1500, "temperature": 0.2}}
        if schema:
            payload["format"] = schema
        request = Request("http://127.0.0.1:11434/api/chat", data=json.dumps(payload).encode(),
                          headers={"Content-Type": "application/json"})
        with urlopen(request, timeout=120) as response:
            raw = response.read(65537)
        if len(raw) > 65536:
            raise ValueError("oversized model response")
        result = json.loads(raw)["message"]["content"]
        if not text_field(result, 16000):
            raise ValueError("empty model response")
        return result.strip()

    def handle(self, path, body):
        if not isinstance(body, dict):
            return 400, {"error": "invalid_request"}
        if not self.slots.acquire(blocking=False):
            return 429, {"error": "busy"}
        try:
            return self.palm(body) if path == PALM_PATH else self.chat(body)
        except (TimeoutError, URLError, OSError):
            return 503, {"error": "model_unavailable"}
        except (ValueError, KeyError, TypeError, AttributeError):
            return 502, {"error": "invalid_model_response"}
        finally:
            self.slots.release()

    def palm(self, body):
        side, image = body.get("hand"), body.get("image")
        if side not in ("left", "right") or not isinstance(image, str) or len(image) > LIMITS[PALM_PATH]:
            return 400, {"error": "invalid_request"}
        try:
            data = base64.b64decode(image, validate=True)
        except ValueError:
            return 400, {"error": "invalid_image"}
        if (len(data) < 33 or len(data) > MAX_IMAGE or
                not data.startswith(b"\x89PNG\r\n\x1a\n") or data[12:16] != b"IHDR" or
                not all(0 < int.from_bytes(data[i:i+4], "big") <= 1280 for i in (16, 20))):
            return 400, {"error": "invalid_image"}
        prompt = (
            "Trả lời tiếng Việt. Xem ảnh một lòng bàn tay. Nếu không phải lòng bàn tay hoặc "
            "không thấy rõ nếp gấp, đặt readable=false và gợi ý chụp lại trong hint. "
            "Mô tả hình dạng thực sự thấy ở tâm đạo (heart), trí đạo (head), sinh đạo (life), "
            "vận mệnh (fate) trong observation. Nếu không thấy đường nào, để hai trường của "
            "đường đó rỗng. Trong reflection đưa ra một gợi ý chiêm nghiệm theo truyền thống, "
            "không kết luận về sức khỏe, tuổi thọ, nhân thân hay dự báo tương lai."
        )
        output = json.loads(self.generate([
            {"role": "system", "content": prompt},
            {"role": "user", "content": f"Bàn tay được chọn: {side}", "images": [image]},
        ], PALM_SCHEMA))
        if output["readable"] is False:
            hint = output.get("hint")
            return 422, {"error": "retake", "hint": hint if text_field(hint, 500) else "Chụp rõ toàn bộ lòng bàn tay."}
        if output["readable"] is not True:
            raise ValueError("invalid result")
        lines = {}
        for name in LINES:
            line = output["lines"][name]
            observation, reflection = line["observation"], line["reflection"]
            if observation == "" and reflection == "":
                continue
            if not text_field(observation, 1000) or not text_field(reflection, 1000):
                raise ValueError("invalid line")
            lines[name] = {"observation": observation.strip(), "reflection": reflection.strip()}
        if not lines:
            return 422, {"error": "retake", "hint": "Các nếp gấp chưa rõ. Hãy chụp lại ở nơi sáng hơn."}
        return 200, {"hand": side, "lines": lines}

    def chat(self, body):
        turns = body.get("messages")
        if not isinstance(turns, list) or not 1 <= len(turns) <= 9 or len(turns) % 2 == 0:
            return 400, {"error": "invalid_request"}
        messages = [{"role": "system", "content": "Bạn là Lunara. Trả lời ngắn gọn bằng tiếng Việt về Tarot, chỉ tay và thiên văn. Phân biệt quan sát với diễn giải mang tính giải trí. Tránh dự đoán chắc chắn."}]
        for index, turn in enumerate(turns):
            role = "assistant" if index % 2 else "user"
            limit = 4000 if role == "assistant" else 1200
            if not isinstance(turn, dict) or turn.get("role") != role or not text_field(turn.get("content"), limit):
                return 400, {"error": "invalid_request"}
            messages.append({"role": role, "content": turn["content"].strip()})
        reply = self.generate(messages)
        if not text_field(reply, 4000):
            raise ValueError("invalid reply")
        return 200, {"reply": reply}
