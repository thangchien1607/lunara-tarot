"""Check the reference HTML and finite invariants of the pre-change app."""

import json
import re
import subprocess
from collections import Counter, deque
from datetime import date
from html.parser import HTMLParser
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
REFERENCE = ROOT / "docs" / "Lunara - Liquid Glass UI (Full 01-28).html"
BASELINE = "ffd616ea86e385f3fee469502c1c511b17998a23"


def require(condition, description):
    if not condition:
        raise AssertionError(description)


def baseline(path):
    return subprocess.run(
        ["git", "show", f"{BASELINE}:lib/{path}"],
        cwd=ROOT,
        check=True,
        capture_output=True,
        encoding="utf-8",
    ).stdout


def fragment(source, pattern):
    match = re.search(pattern, source, re.DOTALL)
    require(match is not None, f"Unrecognized source shape: {pattern}")
    return match[1]


def compact(source):
    return re.sub(r"\s+", "", source)


class Board(HTMLParser):
    def __init__(self, html):
        super().__init__()
        self.frames = []
        self.links = []
        self.handlers = []
        self.scripts = []
        self.navigation_tags = []
        self._script_source = None
        self.feed(html)

    def handle_starttag(self, tag, attrs):
        attributes = dict(attrs)
        if tag == "iframe":
            self.frames.append(attributes)
        if tag in {"base", "embed", "form", "object"} or (
            tag == "meta" and attributes.get("http-equiv", "").lower() == "refresh"
        ):
            self.navigation_tags.append(tag)
        if tag == "a":
            self.links.append(attributes.get("href"))
        if tag == "script":
            self._script_source = ""
        self.handlers.extend(
            (name, value) for name, value in attrs if name.startswith("on")
        )

    def handle_data(self, data):
        if self._script_source is not None:
            self._script_source += data

    def handle_endtag(self, tag):
        if tag == "script":
            self.scripts.append(self._script_source)
            self._script_source = None


def check_reference():
    html = REFERENCE.read_text(encoding="utf-8-sig")
    payload = fragment(html, r'<script type="application/json" id="__screens">(.*?)</script>')
    screens = json.loads(payload, object_pairs_hook=list)
    catalog = Board(html)
    expected = {f"screen_{number:02d}" for number in range(1, 29)}
    require(
        Counter(key for key, _ in screens) == Counter(expected),
        "reference JSON must contain every screen exactly once",
    )
    require(
        Counter(frame.get("data-screen") for frame in catalog.frames) == Counter(expected),
        "reference gallery must contain every screen exactly once",
    )
    require(
        all((frame.get("width"), frame.get("height")) == ("390", "844")
            for frame in catalog.frames),
        "reference gallery dimensions must be 390 x 844",
    )
    print("VERIFIED Reference catalog: 28 unique boards, each 390 x 844.")

    handlers = []
    custom_scripts = []
    for key, html in screens:
        board = Board(html)
        require(not board.frames and not board.navigation_tags, f"{key} loads another document")
        require(
            all(link and link.startswith("#") for link in board.links),
            f"{key} has a link outside its document",
        )
        handlers.extend((key, name, value) for name, value in board.handlers)
        custom_scripts.extend(
            (key, script) for script in board.scripts
            if script.strip() and not script.lstrip().startswith("tailwind.config")
        )
    require(
        handlers == [("screen_18", "onclick", "history.back()")],
        "re-evaluate explicit click handlers",
    )
    require(
        len(custom_scripts) == 1 and custom_scripts[0][0] == "screen_18",
        "re-evaluate custom scripts",
    )
    privacy_script = custom_scripts[0][1]
    require(
        all(needle in privacy_script for needle in (
            "isToggled = !isToggled",
            "toggle.setAttribute('aria-checked', isToggled)",
        )),
        "re-evaluate local privacy switch transitions",
    )
    print("COUNTEREXAMPLE Reference flow: screen 01 has no transition to screen 02.")


def check_zodiac(data, user):
    zodiac = fragment(data, r"zodiacSigns = \[(.*?)\n  \];")
    entries = re.findall(
        r"id: '(\w+)',.*?dateRange: '(\d\d)/(\d\d) – (\d\d)/(\d\d)'",
        zodiac,
        re.DOTALL,
    )
    require(
        len(entries) == len({entry[0] for entry in entries}) == 12,
        "zodiac IDs must be unique",
    )
    require(
        len(re.findall(r"\w+Score: (\d+)", zodiac)) == 60
        and all(0 <= int(score) <= 100 for score in re.findall(r"\w+Score: (\d+)", zodiac)),
        "zodiac scores must be percentages",
    )
    code = fragment(user, r"String _computeZodiacId\(int d, int m\) \{(.*?)\n  }")
    pattern = (
        r"\s*if \(\(m == (\d+) && d >= (\d+)\) \|\| "
        r"\(m == (\d+) && d <= (\d+)\)\) return '(\w+)';"
    )
    rules = re.findall(pattern, code)
    default = re.fullmatch(r"\s*return '(\w+)';\s*", re.sub(pattern, "", code))
    require(len(rules) == 11 and default is not None, "unrecognized zodiac branch rules")

    def zodiac_id(day, month):
        for first_month, first_day, last_month, last_day, sign in rules:
            if (month == int(first_month) and day >= int(first_day)) or (
                month == int(last_month) and day <= int(last_day)
            ):
                return sign
        return default[1]

    def advertised_signs(day, month):
        target = (month, day)
        matches = []
        for sign, first_day, first_month, last_day, last_month in entries:
            first = int(first_month), int(first_day)
            last = int(last_month), int(last_day)
            if (first <= target <= last if first <= last else target >= first or target <= last):
                matches.append(sign)
        return matches

    year_start = date(2000, 1, 1)
    for ordinal in range(year_start.toordinal(), date(2001, 1, 1).toordinal()):
        valid_day = date.fromordinal(ordinal)
        require(
            advertised_signs(valid_day.day, valid_day.month) == [
                zodiac_id(valid_day.day, valid_day.month)
            ],
            f"zodiac partition disagrees on {valid_day}",
        )
    print("PROVED Baseline zodiac partition: all 366 possible valid month/day pairs.")
    require(
        "birthDay:nextDay,birthMonth:nextMonth" in compact(user)
        and "finalnextDay=day??state.birthDay;finalnextMonth=month??state.birthMonth;"
        "finald=int.tryParse(nextDay)??8;finalm=int.tryParse(nextMonth)??3;"
        in compact(user),
        "re-evaluate baseline date validation",
    )
    print(f"COUNTEREXAMPLE Baseline birth date: 31/02/1999 is stored as {zodiac_id(31, 2)}.")


def check_compatibility(data):
    compatibility = baseline("modules/astrology/pages/zodiac_compatibility_screen.dart")
    code = compact(compatibility)
    require(
        "finalsameElement=signA.element==signB.element;"
        "finalscore=sameElement?88:79+((_signAIndex+_signBIndex)%14);" in code,
        "re-evaluate compatibility score",
    )
    elements = re.findall(r"element: '([^']+)'", data)
    require(len(elements) == 12, "re-evaluate compatibility input domain")

    def score(first, second):
        return 88 if elements[first] == elements[second] else 79 + (first + second) % 14

    for first in range(len(elements)):
        for second in range(len(elements)):
            require(
                79 <= score(first, second) <= 92 and score(first, second) == score(second, first),
                f"invalid compatibility score on indices {first}, {second}",
            )
    print("PROVED Baseline compatibility score: 144 sign pairs are symmetric and bounded.")


def check_user_state(user):
    initial_quota = int(fragment(user, r"this\.freeChatRemaining = (\d+)"))
    initials = fragment(user, r"this\.interests = const \[(.*?)\]")
    initial_interests = frozenset(re.findall(r"'([^']+)'", initials))
    interest_source = baseline("modules/onboarding/pages/profile_interests_screen.dart")
    items = fragment(interest_source, r"_interestItems = \[(.*?)\n  \];")
    choices = re.findall(r"\('([^']+)'", items)
    require(initial_interests <= set(choices), "default interests absent from picker")
    packed_code = compact(user)
    require(
        compact("""
        void toggleInterest(String item) {
          final next = List<String>.from(state.interests);
          if (next.contains(item)) {
            if (next.length > 1) next.remove(item);
          } else {
            next.add(item);
          }
          emit(state.copyWith(interests: next));
        }
        """) in packed_code,
        "re-evaluate interest transition",
    )
    require(
        compact("""
        void decrementFreeChat() {
          if (!state.isPremium && state.freeChatRemaining > 0) {
            emit(state.copyWith(freeChatRemaining: state.freeChatRemaining - 1));
          }
        }
        """) in packed_code
        and "activatePremium()=>emit(state.copyWith(isPremium:true));" in packed_code
        and "this.isPremium=false" in packed_code,
        "re-evaluate quota transitions",
    )
    todo = deque([(initial_interests, initial_quota, False)])
    visited = set()
    while todo:
        state = todo.popleft()
        if state in visited:
            continue
        interests, quota, premium = state
        require(interests and 0 <= quota <= initial_quota, f"invalid reachable state: {state}")
        visited.add(state)
        for item in choices:
            next_interests = interests | {item}
            if item in interests and len(interests) > 1:
                next_interests = interests - {item}
            todo.append((next_interests, quota, premium))
        todo.append((interests, quota, True))
        todo.append((interests, quota - 1 if not premium and quota else quota, premium))
    require(
        len(visited) == (2 ** len(choices) - 1) * (initial_quota + 1) * 2,
        "user-state reachability exploration did not cover every nonempty subset and quota",
    )
    print(f"PROVED Baseline quota and interest transitions: {len(visited)} reachable states.")
    require(
        "finalList<String>interests;" in packed_code
        and "interests:interests??this.interests" in packed_code,
        "re-evaluate state list exposure",
    )
    print("COUNTEREXAMPLE Baseline state exposure: toggleInterest, then state.interests.clear().")
    app = compact(baseline("app.dart"))
    splash = compact(baseline("modules/splash/presentation/splash_screen.dart"))
    require(
        "this.onboardingDone=false" in packed_code
        and "completeOnboarding()=>emit(state.copyWith(onboardingDone:true));" in packed_code
        and "BlocProvider(create:(_)=>LunaraUserCubit())" in app
        and "context.router.replace(done?constMainRoute():constOnboardingRoute());" in splash,
        "re-evaluate onboarding persistence",
    )
    print("COUNTEREXAMPLE Baseline onboarding persistence: complete onboarding and restart.")


def check_tarot_and_palm_data(data):
    spreads = fragment(data, r"tarotSpreads = \[(.*?)\n  \];")
    definitions = re.findall(
        r"id: '(\w+)',.*?cardCount: (\d+),\s*slotLabels: \[(.*?)\]",
        spreads,
        re.DOTALL,
    )
    require(len(definitions) == len({item[0] for item in definitions}) == 6, "spread IDs overlap")
    picker = baseline("modules/tarot/pages/tarot_pick_cards_screen.dart")
    capacity = int(fragment(picker, r"itemCount: (\d+)"))
    require(
        all(0 < int(count) <= capacity and int(count) == len(re.findall(r"'[^']+'", labels))
            for _, count, labels in definitions),
        "every spread must have enough deck positions and exactly one label per slot",
    )
    deck = fragment(data, r"static List<TarotCardData> _buildAll78Cards\(\) \{(.*?)return list;")
    majors, suits, ranks = (
        re.findall(r"^\s*\('([^']+)'", fragment(deck, rf"const {name} = \[(.*?)\];"), re.MULTILINE)
        for name in ("majors", "suits", "ranks")
    )
    require(
        len(set(majors)) == len(majors) == 22
        and len(set(suits)) == len(suits) == 4
        and len(set(ranks)) == len(ranks) == 14,
        "tarot card data must have 22 unique major numerals and 14 ranks in four suits",
    )
    require(
        all(needle in compact(deck) for needle in (
            "for(vari=0;i<majors.length;i++)",
            "index:i,",
            "varidx=22;",
            "for(final(suitKey,suitVi,suitEn,sym)insuits)",
            "for(varr=0;r<ranks.length;r++)",
            "index:idx++,",
        )),
        "re-evaluate tarot deck construction",
    )
    lines = fragment(data, r"palmLines = \[(.*?)\n  \];")
    line_ids = re.findall(r"id: '(\w+)'", lines)
    require(len(line_ids) == len(set(line_ids)) == 4, "palm result requires four line entries")
    print("PROVED Baseline catalogs: 78 indexed tarot cards, six valid spreads, four palm lines.")

    code = compact(picker)
    require(
        all(needle in code for needle in (
            "if(_pickedCardIndices.contains(deckPosition))return;",
            "if(_pickedCardIndices.length>=_spread.cardCount)return;",
            "_pickedCardIndices.add(deckPosition)",
            "_pickedCardIndices.clear();",
            "Random().nextInt(22)",
            "if(_pickedCardIndices.length==_spread.cardCount)"
            "{Future.delayed(constDuration(milliseconds:450),(){if(!mounted)return;",
            "cardIndex:(17+_shuffleSeed)%22,",
        )),
        "re-evaluate tarot selection transitions",
    )
    print("PROVED Baseline tarot selection: duplicates cannot increase the selected count.")
    print("COUNTEREXAMPLE Baseline tarot result: complete spread, shuffle, then wait 450 ms.")
    print("COUNTEREXAMPLE Baseline tarot result: different picks yield card 17 at the initial seed.")


def check_palm_flow():
    camera = baseline("modules/palmistry/pages/palm_camera_screen.dart")
    analyzing = baseline("modules/palmistry/pages/palm_analyzing_screen.dart")
    require(
        compact(camera).count("onTap:()=>context.router.push(PalmAnalyzingRoute(handSide:widget.handSide),)") == 2
        and "context.router.replace(PalmResultRoute(handSide:widget.handSide));" in compact(analyzing)
        and "Timer(constDuration(milliseconds:2600),(){if(!mounted)return;" in compact(analyzing),
        "re-evaluate baseline palm validation",
    )
    print("COUNTEREXAMPLE Baseline palm result: tap the shutter with no image and wait 2600 ms.")


def main():
    check_reference()
    data = baseline("modules/lunara_data/lunara_mock_data.dart")
    user = baseline("modules/lunara_data/lunara_user_cubit.dart")
    check_zodiac(data, user)
    check_compatibility(data)
    check_user_state(user)
    check_tarot_and_palm_data(data)
    check_palm_flow()


if __name__ == "__main__":
    main()
