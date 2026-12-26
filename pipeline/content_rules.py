"""JSON Schema 表達不了的注音內容規則：符號完整性、引用、拼讀順序、解鎖前置、字串掃描。

每個檢查回傳 Issue 清單；規則代號說明見 content/README.md。
"""

from __future__ import annotations

import re
import unicodedata
from dataclasses import dataclass
from typing import Any, Iterator

EXPECTED_SYMBOLS = (
    "ㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘㄙ"
    "ㄧㄨㄩ"
    "ㄚㄛㄜㄝㄞㄟㄠㄡㄢㄣㄤㄥㄦ"
)
GROUP_COUNTS = {"initial": 21, "medial": 3, "final": 13}
AUDIO_KEY = re.compile(r"^(zhuyin_[a-z0-9]+|tone_(?:[1-4]|neutral)|syllable_[a-z]+(?:[1-5]|_neutral)|word_[a-z0-9_]+)$")
SPELL_GROUPS = ("initial", "medial", "final")

BANNED_WORDS = ("錯了", "错了", "不對", "不对", "答錯", "答错", "失敗", "失败", "不正確", "不正确", "笨")

LEAK_PATTERNS = (
    re.compile(r"(?i)data:[a-z]+/"),
    re.compile(r"(?i)://|javascript:|file:|www\."),
    re.compile(r"[\w.+-]+@[\w-]+\.[\w.-]+"),
    re.compile(r"\+?\(?\d[\d\s().-]{7,}\d"),
)

PROSE_LEAK_PATTERNS = (
    re.compile(r"(?i)[a-z0-9-]+\.(?:com|net|org|io|tw|app|dev|xyz|info|ai|co|me|cc|ly|gg)(?![a-z])"),
    re.compile(r"[:@]"),
)
PROSE_KEYS = frozenset({
    "zh-Hant", "title", "prompt", "tts_text", "example_word", "label", "text",
    "name", "spoken_prefix", "zhuyin",
})
ZHUYIN_GLYPHS = frozenset(EXPECTED_SYMBOLS)
IMAGE_KEY = re.compile(r"^(car|prop)_[a-z0-9_]+$")


@dataclass(frozen=True)
class Issue:
    code: str
    path: str
    message: str


def walk_strings(node: Any, path: str = "$") -> Iterator[tuple[str, str]]:
    if isinstance(node, dict):
        for key, value in node.items():
            yield from walk_strings(value, f"{path}.{key}")
    elif isinstance(node, list):
        for index, value in enumerate(node):
            yield from walk_strings(value, f"{path}[{index}]")
    elif isinstance(node, str):
        yield path, node


def _is_prose(path: str) -> bool:
    return path.rsplit(".", 1)[-1].split("[", 1)[0] in PROSE_KEYS


def _visible(value: str) -> str:
    return "".join(char for char in value if unicodedata.category(char) != "Cf")


def check_strings(doc: Any) -> list[Issue]:
    issues = []
    for path, value in walk_strings(doc):
        if unicodedata.normalize("NFC", value) != value:
            issues.append(Issue("R-NFC", path, "字串不是 NFC 正規化"))
        visible = _visible(value)
        patterns = LEAK_PATTERNS + (PROSE_LEAK_PATTERNS if _is_prose(path) else ())
        if any(pattern.search(visible) for pattern in patterns):
            issues.append(Issue("R-STRING-LEAK", path, "字串含網址、網域、data URI、email、電話或半形 : @"))
        found = [word for word in BANNED_WORDS if word in visible]
        if found:
            issues.append(Issue("R-BANNED-WORD", path, f"含禁用詞：{'、'.join(found)}"))
    return issues


def _dup_ids(items: list[dict], path: str) -> list[Issue]:
    seen: dict[str, int] = {}
    issues = []
    for index, item in enumerate(items):
        item_id = item.get("id")
        if not isinstance(item_id, str):
            continue
        if item_id in seen:
            issues.append(Issue("R-DUP-ID", f"{path}[{index}].id", f"id 重複：{item_id}"))
        else:
            seen[item_id] = index
    return issues


def check_symbols(doc: dict) -> list[Issue]:
    issues: list[Issue] = []
    symbols = doc.get("symbols") or []
    tones = doc.get("tones") or []
    compounds = doc.get("compounds") or []
    issues += _dup_ids(symbols, "$.symbols")
    issues += _dup_ids(tones, "$.tones")
    issues += _dup_ids(compounds, "$.compounds")

    glyphs = [item.get("symbol") for item in symbols]
    if tuple(glyphs) != tuple(EXPECTED_SYMBOLS):
        issues.append(Issue("R-SYMBOLS", "$.symbols", "37 個注音符號不完整或順序不符"))
    counts = {group: sum(1 for item in symbols if item.get("group") == group) for group in GROUP_COUNTS}
    if counts != GROUP_COUNTS:
        issues.append(Issue("R-SYMBOLS", "$.symbols", f"聲介韻數量不符：{counts}"))

    audio_keys = []
    for index, item in enumerate(symbols):
        key = item.get("audio_key", "")
        audio_keys.append(key)
        if not isinstance(key, str) or not key.startswith("zhuyin_") or not AUDIO_KEY.match(key):
            issues.append(Issue("R-AUDIO-KEY", f"$.symbols[{index}].audio_key", f"音檔 key 格式不對：{key}"))
        if not item.get("tts_text"):
            issues.append(Issue("R-TTS", f"$.symbols[{index}].tts_text", "缺少系統語音要念的文字"))
    if len(audio_keys) != len(set(audio_keys)):
        issues.append(Issue("R-DUP-ID", "$.symbols", "audio_key 重複"))

    tone_values = [item.get("tone") for item in tones]
    if tone_values != [1, 2, 3, 4, 5]:
        issues.append(Issue("R-TONES", "$.tones", "聲調必須依序為 1–4 與輕聲 5"))
    expected_tone_keys = ["tone_1", "tone_2", "tone_3", "tone_4", "tone_neutral"]
    if [item.get("audio_key") for item in tones] != expected_tone_keys:
        issues.append(Issue("R-AUDIO-KEY", "$.tones", "聲調音檔 key 必須是 tone_1…tone_4 與 tone_neutral"))

    symbol_ids = {item.get("id") for item in symbols}
    groups = {item.get("id"): item.get("group") for item in symbols}
    for index, item in enumerate(compounds):
        parts = item.get("parts") or []
        if any(part not in symbol_ids for part in parts):
            issues.append(Issue("R-REF", f"$.compounds[{index}].parts", "結合韻引用了不存在的符號"))
        elif [groups.get(part) for part in parts] != ["medial", "final"]:
            issues.append(Issue("R-SPELL", f"$.compounds[{index}].parts", "結合韻必須是介音＋韻母"))
        key = item.get("audio_key", "")
        if not isinstance(key, str) or not AUDIO_KEY.match(key):
            issues.append(Issue("R-AUDIO-KEY", f"$.compounds[{index}].audio_key", f"音檔 key 格式不對：{key}"))
    return issues


def check_level(doc: dict, catalog: dict | None, known_levels: dict[str, int]) -> list[Issue]:
    issues: list[Issue] = []
    lessons = doc.get("lessons") or []
    issues += _dup_ids(lessons, "$.lessons")
    activities = [activity for lesson in lessons for activity in lesson.get("activities") or []]
    issues += _dup_ids(activities, "$.lessons.activities")

    level = doc.get("level")
    for req in doc.get("unlock_requires") or []:
        if req not in known_levels:
            issues.append(Issue("R-UNLOCK", "$.unlock_requires", f"解鎖前置不存在：{req}"))
        elif isinstance(level, int) and known_levels[req] >= level:
            issues.append(Issue("R-UNLOCK", "$.unlock_requires", f"解鎖前置必須是較低等級：{req}"))

    if catalog is None:
        return issues

    symbols = {item["id"]: item for item in catalog.get("symbols") or []}
    tones = {item["id"] for item in catalog.get("tones") or []}
    compounds = {item["id"] for item in catalog.get("compounds") or []}

    def exists(kind: str, item_id: str) -> bool:
        return {
            "symbol": item_id in symbols,
            "tone": item_id in tones,
            "compound": item_id in compounds,
            "syllable": item_id.startswith("syllable_"),
            "word": item_id.startswith("word_"),
        }.get(kind, False)

    for lesson_index, lesson in enumerate(lessons):
        for act_index, activity in enumerate(lesson.get("activities") or []):
            path = f"$.lessons[{lesson_index}].activities[{act_index}]"
            kind = activity.get("type")
            if kind == "symbol_card":
                if activity.get("symbol_id") not in symbols:
                    issues.append(Issue("R-REF", f"{path}.symbol_id", "認讀卡引用了不存在的符號"))
            elif kind in {"listen_pick", "picture_pick", "tone_pick"}:
                audio = activity.get("audio") or {}
                audio_kind, audio_id = audio.get("kind"), audio.get("id")
                if not exists(str(audio_kind), str(audio_id)):
                    issues.append(Issue("R-REF", f"{path}.audio", f"發音項目不存在：{audio_id}"))
                options = activity.get("options") or []
                answer = activity.get("answer")
                if answer not in options:
                    issues.append(Issue("R-REF", f"{path}.answer", "正確答案不在選項裡"))
                if kind != "listen_pick" or audio_kind in {"symbol", "tone", "compound"}:
                    pool = symbols if audio_kind == "symbol" or kind == "picture_pick" else tones if kind == "tone_pick" or audio_kind == "tone" else compounds
                    if kind == "listen_pick" and audio_kind == "word":
                        pool = None
                    if pool is not None:
                        missing = [item for item in options if item not in pool]
                        if missing:
                            issues.append(Issue("R-REF", f"{path}.options", f"選項引用不存在：{'、'.join(missing)}"))
            elif kind == "spell_drag":
                issues += _check_spell(activity, symbols, path)
            elif kind == "match_drag":
                items = {item.get("id") for item in activity.get("items") or []}
                targets = {item.get("id") for item in activity.get("targets") or []}
                pairs = activity.get("pairs") or {}
                if set(pairs) != items or not set(pairs.values()).issubset(targets):
                    issues.append(Issue("R-REF", f"{path}.pairs", "配對不完整"))
            elif kind == "group_drag":
                items = {item.get("id") for item in activity.get("items") or []}
                groups = {item.get("id") for item in activity.get("groups") or []}
                assignments = activity.get("assignments") or {}
                if set(assignments) != items or not set(assignments.values()).issubset(groups):
                    issues.append(Issue("R-REF", f"{path}.assignments", "分組不完整"))
            else:
                issues.append(Issue("R-KIND", f"{path}.type", f"未知的題型：{kind}"))
    return issues


def _check_spell(activity: dict, symbols: dict, path: str) -> list[Issue]:
    issues = []
    parts = activity.get("parts") or []
    order = activity.get("correct_order") or []
    items = [item.get("id") for item in activity.get("items") or []]
    if parts != order:
        issues.append(Issue("R-SPELL", f"{path}.parts", "拼讀 parts 必須等於 correct_order"))
    if any(part not in items for part in order):
        issues.append(Issue("R-REF", f"{path}.correct_order", "正解符號不在卡片裡"))
    groups = []
    for part in parts:
        symbol = symbols.get(part)
        if symbol is None:
            issues.append(Issue("R-REF", f"{path}.parts", f"拼讀引用了不存在的符號：{part}"))
        else:
            groups.append(symbol["group"])
    expected = [group for group in SPELL_GROUPS if group in groups]
    if groups and groups != expected:
        issues.append(Issue("R-SPELL", f"{path}.parts", "拼讀順序必須是聲母→介音→韻母"))
    audio = activity.get("audio") or {}
    audio_id = str(audio.get("id") or "")
    if audio.get("kind") != "syllable" or not audio_id.startswith("syllable_"):
        issues.append(Issue("R-AUDIO-KEY", f"{path}.audio", "拼讀音檔必須是 syllable_ 開頭"))
    return issues


def check_episode_index(doc: dict, episode_ids: set[str]) -> list[Issue]:
    issues: list[Issue] = []
    listed = doc.get("episodes") or []
    if len(listed) != len(set(listed)):
        issues.append(Issue("R-DUP-ID", "$.episodes", "index 的 episode id 重複"))
    missing = [item for item in listed if item not in episode_ids]
    extra = sorted(episode_ids - set(listed))
    if missing:
        issues.append(Issue("R-EP-REF", "$.episodes", f"index 指向不存在的集：{'、'.join(missing)}"))
    if extra:
        issues.append(Issue("R-EP-REF", "$.episodes", f"有 episode 檔沒列在 index：{'、'.join(extra)}"))
    return issues


def check_episode(doc: dict, catalog: dict | None) -> list[Issue]:
    issues: list[Issue] = []
    characters = doc.get("characters") or []
    words = doc.get("words") or []
    issues += _dup_ids(characters, "$.characters")
    issues += _dup_ids(words, "$.words")
    word_map = {item.get("id"): item for item in words if isinstance(item.get("id"), str)}
    character_map = {item.get("id"): item for item in characters if isinstance(item.get("id"), str)}
    symbol_ids = {item.get("id") for item in (catalog or {}).get("symbols") or []}

    for index, character in enumerate(characters):
        vehicle = character.get("vehicle_word")
        if vehicle not in word_map:
            issues.append(Issue("R-EP-REF", f"$.characters[{index}].vehicle_word", f"找不到詞：{vehicle}"))
        image = character.get("image")
        if isinstance(image, str) and not IMAGE_KEY.match(image):
            issues.append(Issue("R-EP-IMAGE", f"$.characters[{index}].image", f"圖 key 格式不對：{image}"))

    cover = doc.get("cover_image")
    if isinstance(cover, str) and not IMAGE_KEY.match(cover):
        issues.append(Issue("R-EP-IMAGE", "$.cover_image", f"圖 key 格式不對：{cover}"))

    for index, word in enumerate(words):
        initial = word.get("initial")
        if catalog is not None and initial not in symbol_ids:
            issues.append(Issue("R-EP-REF", f"$.words[{index}].initial", f"開頭音不存在：{initial}"))
        tts = word.get("tts_text") or ""
        if not tts:
            issues.append(Issue("R-EP-TTS", f"$.words[{index}].tts_text", "缺少系統語音要念的文字"))
        elif tts in ZHUYIN_GLYPHS or tts == word.get("zhuyin"):
            issues.append(Issue("R-EP-TTS", f"$.words[{index}].tts_text", "tts_text 不得只是注音字形"))
        audio_key = word.get("audio_key") or ""
        if not isinstance(audio_key, str) or not AUDIO_KEY.match(audio_key) or not str(audio_key).startswith("word_"):
            issues.append(Issue("R-AUDIO-KEY", f"$.words[{index}].audio_key", f"音檔 key 格式不對：{audio_key}"))
        image = word.get("image")
        if isinstance(image, str) and not IMAGE_KEY.match(image):
            issues.append(Issue("R-EP-IMAGE", f"$.words[{index}].image", f"圖 key 格式不對：{image}"))

    rounds = ((doc.get("stages") or {}).get("find_car") or {}).get("rounds") or []
    issues += _dup_ids(rounds, "$.stages.find_car.rounds")
    for index, round_ in enumerate(rounds):
        path = f"$.stages.find_car.rounds[{index}]"
        target = round_.get("target")
        word = word_map.get(target)
        if word is None:
            issues.append(Issue("R-EP-REF", f"{path}.target", f"找不到詞：{target}"))
        options = round_.get("options") or []
        if not (2 <= len(options) <= 3) or len(options) != len(set(options)):
            issues.append(Issue("R-EP-OPTIONS", f"{path}.options", "一階每題要有 2–3 個不重複選項"))
        missing_options = [item for item in options if item not in character_map]
        if missing_options:
            issues.append(Issue("R-EP-REF", f"{path}.options", f"選項引用不存在：{'、'.join(missing_options)}"))
        answer = None
        if word is not None:
            answer = next((item.get("id") for item in characters if item.get("vehicle_word") == target), None)
        if answer is None or answer not in options:
            issues.append(Issue("R-EP-OPTIONS", f"{path}.options", "正解對應的車必須在選項中"))
        if round_.get("prompt") == "initial":
            if not round_.get("spoken_prefix"):
                issues.append(Issue("R-REQUIRED", f"{path}.spoken_prefix", "開頭音題目要有 spoken_prefix"))
            if word is not None:
                for option in options:
                    if option == answer:
                        continue
                    other = character_map.get(option) or {}
                    other_word = word_map.get(other.get("vehicle_word"))
                    if other_word and other_word.get("initial") == word.get("initial"):
                        issues.append(Issue("R-EP-INITIAL", f"{path}.options", "干擾車開頭音不得和正解相同"))
                        break
        elif round_.get("spoken_prefix"):
            issues.append(Issue("R-CLOSED", f"{path}.spoken_prefix", "唸詞題目不得出現 spoken_prefix"))
    issues += _check_syllables(doc.get("syllables") or [], catalog)
    issues += _check_merge_cars(doc, catalog)
    return issues


def _catalog_parts(catalog: dict | None) -> tuple[dict[str, dict], dict[str, list[str]]]:
    """符號 id → 符號；結合韻 id → 拆開的符號 id。id 重複另有 R-DUP-ID，這裡以先出現的為準。"""
    symbols = {item.get("id"): item for item in reversed((catalog or {}).get("symbols") or [])}
    compounds = {item.get("id"): item.get("parts") or [] for item in (catalog or {}).get("compounds") or []}
    return symbols, compounds


def _check_syllables(syllables: list[dict], catalog: dict | None) -> list[Issue]:
    issues = _dup_ids(syllables, "$.syllables")
    symbols, _ = _catalog_parts(catalog)
    for index, syllable in enumerate(syllables):
        path = f"$.syllables[{index}]"
        zhuyin = syllable.get("zhuyin") or ""
        parts = syllable.get("parts") or []
        missing = [part for part in parts if part not in symbols]
        if catalog is not None and missing:
            issues.append(Issue("R-EP-REF", f"{path}.parts", f"符號不存在：{'、'.join(missing)}"))
        elif catalog is not None and "".join(symbols[part].get("symbol") or "" for part in parts) != zhuyin:
            issues.append(Issue("R-EP-SPELL", f"{path}.parts", f"拼法和 {zhuyin} 不一致"))
        tts = syllable.get("tts_text") or ""
        if not tts or tts == zhuyin or all(char in ZHUYIN_GLYPHS for char in tts):
            issues.append(Issue("R-EP-TTS", f"{path}.tts_text", "音節的 tts_text 不得只是注音字形"))
        audio_key = syllable.get("audio_key") or ""
        if not AUDIO_KEY.match(audio_key) or not audio_key.startswith("syllable_"):
            issues.append(Issue("R-AUDIO-KEY", f"{path}.audio_key", f"音檔 key 格式不對：{audio_key}"))
    return issues


def _check_merge_cars(doc: dict, catalog: dict | None) -> list[Issue]:
    """二階：第 1 題當教學、沒有干擾車；之後每題剛好一台干擾韻母車。"""
    rounds = ((doc.get("stages") or {}).get("merge_cars") or {}).get("rounds") or []
    issues = _dup_ids(rounds, "$.stages.merge_cars.rounds")
    symbols, compounds = _catalog_parts(catalog)
    syllables = {item.get("id"): item for item in doc.get("syllables") or []}
    words = {item.get("id") for item in doc.get("words") or []}

    def is_final(car: str) -> bool:
        return car in compounds or (symbols.get(car) or {}).get("group") in ("medial", "final")

    for index, round_ in enumerate(rounds):
        path = f"$.stages.merge_cars.rounds[{index}]"
        syllable = syllables.get(round_.get("syllable"))
        if syllable is None:
            issues.append(Issue("R-EP-REF", f"{path}.syllable", f"找不到音節：{round_.get('syllable')}"))
        if "word" in round_ and round_["word"] not in words:
            issues.append(Issue("R-EP-REF", f"{path}.word", f"找不到詞：{round_['word']}"))
        distractors = round_.get("distractors") or []
        if len(distractors) != (0 if index == 0 else 1):
            issues.append(Issue("R-EP-MERGE", f"{path}.distractors", "第 1 題不放干擾車，之後每題剛好一台"))
        initial, final = round_.get("initial_car"), round_.get("final_car")
        if final in distractors:
            issues.append(Issue("R-EP-MERGE", f"{path}.distractors", "干擾車不得和正解相同"))
        if catalog is None:
            continue
        missing = [car for car in [initial, final, *distractors] if car not in symbols and car not in compounds]
        if missing:
            issues.append(Issue("R-EP-REF", path, f"車上的符號不存在：{'、'.join(map(str, missing))}"))
            continue
        if (symbols.get(initial) or {}).get("group") != "initial":
            issues.append(Issue("R-EP-MERGE", f"{path}.initial_car", "左邊的車必須是聲母"))
        elif not all(is_final(car) for car in [final, *distractors]):
            issues.append(Issue("R-EP-MERGE", f"{path}.final_car", "右邊的車必須是介音、韻母或結合韻"))
        elif syllable is not None and [initial, *compounds.get(final, [final])] != (syllable.get("parts") or []):
            issues.append(Issue("R-EP-SPELL", path, "兩台車合起來和音節不一致"))
    return issues


def check_course(levels: list[dict]) -> list[Issue]:
    issues = []
    numbers = [doc.get("level") for doc in levels]
    ids = [doc.get("level_id") for doc in levels]
    if sorted(n for n in numbers if isinstance(n, int)) != [1, 2, 3, 4] or len(levels) != 4:
        issues.append(Issue("R-LEVEL-ORDER", "$", "必須剛好有 L1–L4 四個等級"))
    if len(ids) != len(set(ids)):
        issues.append(Issue("R-DUP-ID", "$", "level_id 重複"))
    ordered = sorted((doc for doc in levels if isinstance(doc.get("level"), int)), key=lambda doc: doc["level"])
    if [doc.get("level") for doc in ordered] != [1, 2, 3, 4]:
        issues.append(Issue("R-LEVEL-ORDER", "$", "等級順序必須是 1→2→3→4"))
    return issues
