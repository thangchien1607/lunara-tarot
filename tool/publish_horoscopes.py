"""Build, validate, and publish the canonical Lunara catalog and daily horoscopes.

Produces `assets/data/catalog.json` as the single versioned source
of truth for the 78-card Tarot deck, 6 spreads, 12 zodiac signs, published
daily horoscopes keyed by (sign, date, locale), and 4 palmistry line descriptors.
"""

from __future__ import annotations

import argparse
import json
from datetime import date, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "assets" / "data" / "catalog.json"

DAILY_THEMES = [
    ("Lắng nghe nhịp thở", "Giữ tốc độ vừa phải giúp bạn nhận ra tín hiệu tinh tế bị bỏ lỡ.", "Dành 5 phút sắp xếp lại một việc nhỏ trước trưa."),
    ("Kết nối chân thành", "Một cuộc trò chuyện ngắn nhưng thật lòng có thể làm dịu cả ngày.", "Gửi lời hỏi thăm tới người bạn trân trọng."),
    ("Sáng rõ ưu tiên", "Tập trung vào điều cốt lõi giúp giảm bớt phân tán năng lượng.", "Chọn tối đa 2 mục tiêu quan trọng nhất hôm nay."),
    ("Cân bằng nội tâm", "Cảm xúc dịu lại khi bạn cho phép mình nghỉ giữa những đầu việc.", "Rời màn hình sớm hơn vào buổi tối để thư giãn."),
    ("Mở lòng đón mới", "Một góc nhìn khác biệt có thể gợi ra cách giải quyết nhẹ nhàng hơn.", "Thử tiếp cận một vấn đề quen thuộc theo hướng mới."),
    ("Vững vàng bước tiếp", "Kiên nhẫn với tiến độ của riêng mình mang lại kết quả bền lâu.", "Ghi nhận một bước tiến nhỏ bạn vừa đạt được."),
    ("Chăm sóc bản thân", "Sự an yên từ thói quen hằng ngày là nền tảng của trực giác tốt.", "Uống đủ nước và đi dạo nhẹ nhàng cuối ngày."),
]


def generate_horoscope_window(start: date, days: int, signs: list[dict]) -> dict:
    """Generate draft prompts for editorial review."""
    entries = {}
    for offset in range(days):
        day = start + timedelta(days=offset)
        iso = day.isoformat()
        day_map = {}
        for sign_idx, sign in enumerate(signs):
            theme_title, theme_msg, theme_adv = DAILY_THEMES[(day.toordinal() + sign_idx) % len(DAILY_THEMES)]
            day_map[sign["id"]] = {
                "sign": sign["id"],
                "date": iso,
                "locale": "vi",
                "publishState": "draft",
                "source": "lunara-template-v1",
                "headline": f"{sign['nameVi']} · {theme_title}",
                "message": (
                    f"Với năng lượng nguyên tố {sign['element']} dưới sự dẫn dắt của {sign['ruler']}, "
                    f"{theme_msg[0].lower()}{theme_msg[1:]}"
                ),
                "advice": theme_adv,
            }
        entries[iso] = day_map
    return entries


def build_catalog(start_date: date, days: int) -> dict:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    astrology = catalog["astrology"]
    astrology["dailyHoroscopes"] = generate_horoscope_window(start_date, days, astrology["signs"])
    return catalog


def validate_catalog(
    catalog: dict, check_start: date | None = None, check_days: int = 0, require_review: bool = False,
) -> dict:
    cards = catalog["tarot"]["cards"]
    assert len(cards) == 78, f"Expected 78 tarot cards, got {len(cards)}"
    assert len({c["id"] for c in cards}) == 78, "Tarot card IDs must be unique"
    assert [c["index"] for c in cards] == list(range(78)), "Tarot card indices must be 0..77"
    assert sum(1 for c in cards if c["arcana"] == "major") == 22
    assert sum(1 for c in cards if c["arcana"] == "minor") == 56
    for card in cards:
        assert all(card[field].strip() for field in (
            "id", "nameEn", "nameVi", "symbol", "uprightMeaning", "advice", "provenance",
        )), f"Incomplete card {card['id']}"
        assert card["keywords"] and all(keyword.strip() for keyword in card["keywords"])

    spreads = catalog["tarot"]["spreads"]
    assert len(spreads) == len({s["id"] for s in spreads}) == 6
    for s in spreads:
        assert 1 <= s["cardCount"] <= 10
        assert len(s["slotLabels"]) == s["cardCount"]

    signs = catalog["astrology"]["signs"]
    assert len(signs) == len({s["id"] for s in signs}) == 12
    for s in signs:
        for k, v in s["scores"].items():
            assert 0 <= v <= 100, f"Invalid score {k}={v} for {s['id']}"

    lines = catalog["palmistry"]["lines"]
    assert len(lines) == len({l["id"] for l in lines}) == 4
    for l in lines:
        assert l.get("observableFinding") and l.get("traditionalMeaning") and l.get("uncertainFallback")

    horoscopes = catalog["astrology"]["dailyHoroscopes"]
    sign_ids = {s["id"] for s in signs}
    published_dates = sorted(horoscopes.keys())
    for d_str, entries in horoscopes.items():
        date.fromisoformat(d_str)
        assert set(entries.keys()) == sign_ids, f"Incomplete sign coverage on {d_str}"
        for sid, entry in entries.items():
            assert entry["publishState"] in {"published", "draft"}
            assert entry["locale"] == "vi" and entry["date"] == d_str and entry["sign"] == sid
            assert all(entry[field].strip() for field in ("headline", "message", "advice", "source"))

    missing = []
    if check_start and check_days > 0:
        for i in range(check_days):
            iso = (check_start + timedelta(days=i)).isoformat()
            if iso not in horoscopes or any(
                horoscopes[iso][sid]["publishState"] != "published" or
                (require_review and not has_review(horoscopes[iso][sid]))
                for sid in sign_ids
            ):
                missing.append(iso)

    return {
        "version": catalog["version"],
        "cards": len(cards),
        "spreads": len(spreads),
        "signs": len(signs),
        "palmLines": len(lines),
        "horoscopeDates": len(published_dates),
        "windowStart": published_dates[0] if published_dates else None,
        "windowEnd": published_dates[-1] if published_dates else None,
        "missingInRequestedWindow": missing,
        "requiresReviewId": require_review,
    }


def has_review(entry: dict) -> bool:
    review = entry.get("reviewId")
    return isinstance(review, str) and bool(review.strip())


def import_editorial(catalog: dict, entries: list[dict]) -> None:
    dates = catalog["astrology"]["dailyHoroscopes"]
    signs = {sign["id"] for sign in catalog["astrology"]["signs"]}
    seen = set()
    for entry in entries:
        key = (entry["date"], entry["sign"], entry["locale"])
        day, sign, locale = key
        if key in seen or sign not in signs or locale != "vi" or date.fromisoformat(day).isoformat() != day:
            raise ValueError(f"Invalid or duplicate horoscope key {key}")
        seen.add(key)
        if entry["publishState"] == "published" and not has_review(entry):
            raise ValueError(f"Published entry {key} needs an editorial review ID")
        dates.setdefault(day, {})[sign] = entry


def main() -> None:
    parser = argparse.ArgumentParser(description="Build and validate Lunara catalog & daily horoscopes.")
    parser.add_argument("--start-date", default="2026-11-28", help="ISO start date for release window")
    parser.add_argument("--days", type=int, default=21, help="Number of days in release window")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check-only", action="store_true", help="Validate existing catalog without writing")
    mode.add_argument("--editorial-input", type=Path, help="Import a JSON array of Vietnamese horoscope entries")
    mode.add_argument("--generate-drafts", type=Path, help="Write a draft catalog to a separate file")
    parser.add_argument("--require-review", action="store_true", help="Require review IDs throughout the requested window")
    args = parser.parse_args()

    start = date.fromisoformat(args.start_date)
    if args.days < 1:
        parser.error("--days must be positive")
    if args.generate_drafts:
        if args.generate_drafts.resolve() == CATALOG_PATH:
            parser.error("Use a separate file for drafts")
        catalog = build_catalog(start, args.days)
    else:
        catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
        if args.editorial_input:
            entries = json.loads(args.editorial_input.read_text(encoding="utf-8"))
            if not isinstance(entries, list):
                parser.error("Editorial input must be an array of entries")
            import_editorial(catalog, entries)
    report = validate_catalog(catalog, start, args.days, args.require_review)
    if args.editorial_input and report["missingInRequestedWindow"]:
        raise SystemExit(f"Missing published coverage for: {report['missingInRequestedWindow']}")
    output = args.generate_drafts or (CATALOG_PATH if args.editorial_input else None)
    if output:
        pending = output.with_suffix(f"{output.suffix}.pending")
        pending.write_text(
            json.dumps(catalog, ensure_ascii=False, separators=(",", ":")) + "\n",
            encoding="utf-8",
        )
        pending.replace(output)
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if not args.generate_drafts and report["missingInRequestedWindow"]:
        raise SystemExit("The requested release window is incomplete")


if __name__ == "__main__":
    main()
