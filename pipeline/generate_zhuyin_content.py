#!/usr/bin/env python3
"""產生 content/zhuyin/ 的符號表與 L1–L4 課程 JSON。內容以這裡為準，改完再跑 pipeline 驗證。"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "content" / "zhuyin"

# 21 聲母、3 介音、13 韻母。tts_text 是系統語音原型實際要念的字（尚未逐一聽測定稿）。
SYMBOLS = [
    ("sym_b", "ㄅ", "initial", "zhuyin_b", "玻", "爸爸"),
    ("sym_p", "ㄆ", "initial", "zhuyin_p", "坡", "婆婆"),
    ("sym_m", "ㄇ", "initial", "zhuyin_m", "摸", "媽媽"),
    ("sym_f", "ㄈ", "initial", "zhuyin_f", "佛", "衣服"),
    ("sym_d", "ㄉ", "initial", "zhuyin_d", "得", "弟弟"),
    ("sym_t", "ㄊ", "initial", "zhuyin_t", "特", "兔子"),
    ("sym_n", "ㄋ", "initial", "zhuyin_n", "訥", "牛奶"),
    ("sym_l", "ㄌ", "initial", "zhuyin_l", "勒", "老師"),
    ("sym_g", "ㄍ", "initial", "zhuyin_g", "哥", "哥哥"),
    ("sym_k", "ㄎ", "initial", "zhuyin_k", "科", "口罩"),
    ("sym_h", "ㄏ", "initial", "zhuyin_h", "喝", "花朵"),
    ("sym_j", "ㄐ", "initial", "zhuyin_j", "基", "雞蛋"),
    ("sym_q", "ㄑ", "initial", "zhuyin_q", "欺", "氣球"),
    ("sym_x", "ㄒ", "initial", "zhuyin_x", "希", "西瓜"),
    ("sym_zh", "ㄓ", "initial", "zhuyin_zh", "知", "蜘蛛"),
    ("sym_ch", "ㄔ", "initial", "zhuyin_ch", "吃", "吃飯"),
    ("sym_sh", "ㄕ", "initial", "zhuyin_sh", "詩", "獅子"),
    ("sym_r", "ㄖ", "initial", "zhuyin_r", "日", "太陽"),
    ("sym_z", "ㄗ", "initial", "zhuyin_z", "資", "桌子"),
    ("sym_c", "ㄘ", "initial", "zhuyin_c", "雌", "刺蝟"),
    ("sym_s", "ㄙ", "initial", "zhuyin_s", "思", "松鼠"),
    ("sym_i", "ㄧ", "medial", "zhuyin_i", "衣", "衣服"),
    ("sym_u", "ㄨ", "medial", "zhuyin_u", "烏", "烏龜"),
    ("sym_iu", "ㄩ", "medial", "zhuyin_iu", "迂", "下雨"),
    ("sym_a", "ㄚ", "final", "zhuyin_a", "阿", "阿姨"),
    ("sym_o", "ㄛ", "final", "zhuyin_o", "喔", "公雞"),
    ("sym_e", "ㄜ", "final", "zhuyin_e", "鵝", "白鵝"),
    ("sym_eh", "ㄝ", "final", "zhuyin_eh", "耶", "椰子"),
    ("sym_ai", "ㄞ", "final", "zhuyin_ai", "哀", "愛心"),
    ("sym_ei", "ㄟ", "final", "zhuyin_ei", "欸", "杯子"),
    ("sym_ao", "ㄠ", "final", "zhuyin_ao", "熬", "蛋糕"),
    ("sym_ou", "ㄡ", "final", "zhuyin_ou", "歐", "海鷗"),
    ("sym_an", "ㄢ", "final", "zhuyin_an", "安", "安全帽"),
    ("sym_en", "ㄣ", "final", "zhuyin_en", "恩", "花盆"),
    ("sym_ang", "ㄤ", "final", "zhuyin_ang", "昂", "骯髒"),
    ("sym_eng", "ㄥ", "final", "zhuyin_eng", "鞥", "蜜蜂"),
    ("sym_er", "ㄦ", "final", "zhuyin_er", "兒", "耳朵"),
]

TONES = [
    {"id": "tone_1", "tone": 1, "mark": "", "audio_key": "tone_1", "tts_text": "媽", "example_word": "媽媽"},
    {"id": "tone_2", "tone": 2, "mark": "ˊ", "audio_key": "tone_2", "tts_text": "麻", "example_word": "麻雀"},
    {"id": "tone_3", "tone": 3, "mark": "ˇ", "audio_key": "tone_3", "tts_text": "馬", "example_word": "馬車"},
    {"id": "tone_4", "tone": 4, "mark": "ˋ", "audio_key": "tone_4", "tts_text": "罵", "example_word": "帽子"},
    {"id": "tone_5", "tone": 5, "mark": "˙", "audio_key": "tone_neutral", "tts_text": "嗎", "example_word": "尾巴"},
]

COMPOUNDS = [
    ("cmp_ia", "ㄧㄚ", ["sym_i", "sym_a"], "zhuyin_ia", "鴨", "鴨子"),
    ("cmp_io", "ㄧㄛ", ["sym_i", "sym_o"], "zhuyin_io", "唷", "哎喲"),
    ("cmp_ie", "ㄧㄝ", ["sym_i", "sym_eh"], "zhuyin_ie", "耶", "爺爺"),
    ("cmp_iao", "ㄧㄠ", ["sym_i", "sym_ao"], "zhuyin_iao", "腰", "腰帶"),
    ("cmp_iou", "ㄧㄡ", ["sym_i", "sym_ou"], "zhuyin_iou", "優", "柚子"),
    ("cmp_ian", "ㄧㄢ", ["sym_i", "sym_an"], "zhuyin_ian", "煙", "燕子"),
    ("cmp_in", "ㄧㄣ", ["sym_i", "sym_en"], "zhuyin_in", "因", "腳印"),
    ("cmp_iang", "ㄧㄤ", ["sym_i", "sym_ang"], "zhuyin_iang", "央", "綿羊"),
    ("cmp_ing", "ㄧㄥ", ["sym_i", "sym_eng"], "zhuyin_ing", "英", "櫻桃"),
    ("cmp_ua", "ㄨㄚ", ["sym_u", "sym_a"], "zhuyin_ua", "蛙", "青蛙"),
    ("cmp_uo", "ㄨㄛ", ["sym_u", "sym_o"], "zhuyin_uo", "窩", "鳥窩"),
    ("cmp_uai", "ㄨㄞ", ["sym_u", "sym_ai"], "zhuyin_uai", "歪", "歪斜"),
    ("cmp_uei", "ㄨㄟ", ["sym_u", "sym_ei"], "zhuyin_uei", "威", "圍巾"),
    ("cmp_uan", "ㄨㄢ", ["sym_u", "sym_an"], "zhuyin_uan", "彎", "彎腰"),
    ("cmp_uen", "ㄨㄣ", ["sym_u", "sym_en"], "zhuyin_uen", "溫", "保溫杯"),
    ("cmp_uang", "ㄨㄤ", ["sym_u", "sym_ang"], "zhuyin_uang", "汪", "汪汪"),
    ("cmp_ueng", "ㄨㄥ", ["sym_u", "sym_eng"], "zhuyin_ueng", "翁", "老翁"),
    ("cmp_iue", "ㄩㄝ", ["sym_iu", "sym_eh"], "zhuyin_iue", "約", "月亮"),
    ("cmp_iuan", "ㄩㄢ", ["sym_iu", "sym_an"], "zhuyin_iuan", "冤", "花園"),
    ("cmp_iun", "ㄩㄣ", ["sym_iu", "sym_en"], "zhuyin_iun", "暈", "頭暈"),
    ("cmp_iong", "ㄩㄥ", ["sym_iu", "sym_eng"], "zhuyin_iong", "雍", "游泳"),
]


def symbol_obj(row: tuple[str, str, str, str, str, str]) -> dict:
    sid, symbol, group, audio_key, tts_text, example = row
    return {
        "id": sid,
        "symbol": symbol,
        "group": group,
        "audio_key": audio_key,
        "tts_text": tts_text,
        "example_word": example,
    }


def catalog() -> dict:
    return {
        "kind": "zhuyin_symbols",
        "schema_version": "1.0.0",
        "symbols": [symbol_obj(row) for row in SYMBOLS],
        "tones": TONES,
        "compounds": [
            {
                "id": cid,
                "text": text,
                "parts": parts,
                "audio_key": audio,
                "tts_text": tts,
                "example_word": example,
            }
            for cid, text, parts, audio, tts, example in COMPOUNDS
        ],
    }


def card(symbol_id: str, symbol: str) -> dict:
    return {"type": "symbol_card", "id": f"act_card_{symbol_id}", "symbol_id": symbol_id, "prompt": f"這是{symbol}"}


def listen(symbol_id: str, options: list[str], act_id: str) -> dict:
    return {
        "type": "listen_pick",
        "id": act_id,
        "audio": {"kind": "symbol", "id": symbol_id},
        "options": options,
        "answer": symbol_id,
    }


def level_1() -> dict:
    groups = [
        ("lvl1_lesson_01", "ㄅㄆㄇㄈ", ["sym_b", "sym_p", "sym_m", "sym_f"]),
        ("lvl1_lesson_02", "ㄉㄊㄋㄌ", ["sym_d", "sym_t", "sym_n", "sym_l"]),
        ("lvl1_lesson_03", "ㄍㄎㄏ", ["sym_g", "sym_k", "sym_h"]),
        ("lvl1_lesson_04", "ㄐㄑㄒ", ["sym_j", "sym_q", "sym_x"]),
        ("lvl1_lesson_05", "ㄓㄔㄕㄖ", ["sym_zh", "sym_ch", "sym_sh", "sym_r"]),
        ("lvl1_lesson_06", "ㄗㄘㄙ", ["sym_z", "sym_c", "sym_s"]),
        ("lvl1_lesson_07", "ㄧㄨㄩ", ["sym_i", "sym_u", "sym_iu"]),
        ("lvl1_lesson_08", "ㄚㄛㄜㄝ", ["sym_a", "sym_o", "sym_e", "sym_eh"]),
        ("lvl1_lesson_09", "ㄞㄟㄠㄡ", ["sym_ai", "sym_ei", "sym_ao", "sym_ou"]),
        ("lvl1_lesson_10", "ㄢㄣㄤㄥㄦ", ["sym_an", "sym_en", "sym_ang", "sym_eng", "sym_er"]),
    ]
    by_id = {row[0]: row[1] for row in SYMBOLS}
    lessons = []
    for lid, title, ids in groups:
        activities = [card(sid, by_id[sid]) for sid in ids]
        activities.append(listen(ids[0], ids[:3] if len(ids) >= 3 else ids, f"act_pick_{ids[0]}"))
        lessons.append({"id": lid, "title": title, "required": True, "activities": activities})
    return {
        "kind": "zhuyin_level",
        "schema_version": "1.0.0",
        "level": 1,
        "level_id": "lvl1_symbols",
        "title": "基礎符號認讀",
        "unlock_requires": [],
        "lessons": lessons,
    }


def level_2() -> dict:
    tone_acts = [
        {
            "type": "tone_pick",
            "id": f"act_{tone['id']}",
            "audio": {"kind": "tone", "id": tone["id"]},
            "options": ["tone_1", "tone_2", "tone_3", "tone_4", "tone_5"],
            "answer": tone["id"],
        }
        for tone in TONES
    ]
    compound_ids = [row[0] for row in COMPOUNDS]
    compound_acts = [
        {
            "type": "listen_pick",
            "id": f"act_pick_{cid}",
            "audio": {"kind": "compound", "id": cid},
            "options": [cid, compound_ids[(i + 1) % len(compound_ids)], compound_ids[(i + 2) % len(compound_ids)]],
            "answer": cid,
        }
        for i, cid in enumerate(compound_ids[:6])
    ]
    return {
        "kind": "zhuyin_level",
        "schema_version": "1.0.0",
        "level": 2,
        "level_id": "lvl2_tones",
        "title": "聲調與結合韻",
        "unlock_requires": ["lvl1_symbols"],
        "lessons": [
            {"id": "lvl2_lesson_01", "title": "四聲與輕聲", "required": True, "activities": tone_acts},
            {"id": "lvl2_lesson_02", "title": "結合韻聽辨", "required": True, "activities": compound_acts},
        ],
    }


def spell(act_id: str, prompt: str, syllable_id: str, items: list[tuple[str, str]], order: list[str], tone: int, parts: list[str]) -> dict:
    return {
        "type": "spell_drag",
        "id": act_id,
        "prompt": prompt,
        "audio": {"kind": "syllable", "id": syllable_id},
        "drag_mode": "order",
        "items": [{"id": sid, "label": label} for sid, label in items],
        "correct_order": order,
        "tone": tone,
        "parts": parts,
    }


def level_3() -> dict:
    return {
        "kind": "zhuyin_level",
        "schema_version": "1.0.0",
        "level": 3,
        "level_id": "lvl3_spelling",
        "title": "二拼與三拼",
        "unlock_requires": ["lvl2_tones"],
        "lessons": [
            {
                "id": "lvl3_lesson_01",
                "title": "二拼練習",
                "required": True,
                "activities": [
                    spell("act_ba1", "排出八的注音", "syllable_ba1", [("sym_b", "ㄅ"), ("sym_a", "ㄚ"), ("sym_p", "ㄆ")], ["sym_b", "sym_a"], 1, ["sym_b", "sym_a"]),
                    spell("act_ma1", "排出媽的注音", "syllable_ma1", [("sym_m", "ㄇ"), ("sym_a", "ㄚ"), ("sym_n", "ㄋ")], ["sym_m", "sym_a"], 1, ["sym_m", "sym_a"]),
                    spell("act_di4", "排出弟的注音", "syllable_di4", [("sym_d", "ㄉ"), ("sym_i", "ㄧ"), ("sym_t", "ㄊ")], ["sym_d", "sym_i"], 4, ["sym_d", "sym_i"]),
                ],
            },
            {
                "id": "lvl3_lesson_02",
                "title": "三拼練習",
                "required": True,
                "activities": [
                    spell("act_guo1", "排出鍋的注音", "syllable_guo1", [("sym_g", "ㄍ"), ("sym_u", "ㄨ"), ("sym_o", "ㄛ"), ("sym_k", "ㄎ")], ["sym_g", "sym_u", "sym_o"], 1, ["sym_g", "sym_u", "sym_o"]),
                    spell("act_hua1", "排出花的注音", "syllable_hua1", [("sym_h", "ㄏ"), ("sym_u", "ㄨ"), ("sym_a", "ㄚ"), ("sym_f", "ㄈ")], ["sym_h", "sym_u", "sym_a"], 1, ["sym_h", "sym_u", "sym_a"]),
                    {
                        "type": "group_drag",
                        "id": "act_group_bpm",
                        "prompt": "分成聲介韻",
                        "drag_mode": "group",
                        "items": [
                            {"id": "sym_b", "label": "ㄅ"},
                            {"id": "sym_i", "label": "ㄧ"},
                            {"id": "sym_a", "label": "ㄚ"},
                        ],
                        "groups": [
                            {"id": "grp_initial", "label": "聲母"},
                            {"id": "grp_medial", "label": "介音"},
                            {"id": "grp_final", "label": "韻母"},
                        ],
                        "assignments": {"sym_b": "grp_initial", "sym_i": "grp_medial", "sym_a": "grp_final"},
                    },
                ],
            },
        ],
    }


def level_4() -> dict:
    return {
        "kind": "zhuyin_level",
        "schema_version": "1.0.0",
        "level": 4,
        "level_id": "lvl4_mixed",
        "title": "聽音詞彙與闖關",
        "unlock_requires": ["lvl3_spelling"],
        "lessons": [
            {
                "id": "lvl4_lesson_01",
                "title": "聽音選詞",
                "required": True,
                "activities": [
                    {
                        "type": "listen_pick",
                        "id": "act_word_baba",
                        "audio": {"kind": "word", "id": "word_ba4ba5", "text": "爸爸"},
                        "options": ["word_ba4ba5", "word_ma1ma5", "word_ge1ge5"],
                        "answer": "word_ba4ba5",
                        "option_labels": {"word_ba4ba5": "爸爸", "word_ma1ma5": "媽媽", "word_ge1ge5": "哥哥"},
                    },
                    {
                        "type": "listen_pick",
                        "id": "act_word_mama",
                        "audio": {"kind": "word", "id": "word_ma1ma5", "text": "媽媽"},
                        "options": ["word_ma1ma5", "word_ba4ba5", "word_yi2yi5"],
                        "answer": "word_ma1ma5",
                        "option_labels": {"word_ma1ma5": "媽媽", "word_ba4ba5": "爸爸", "word_yi2yi5": "阿姨"},
                    },
                ],
            },
            {
                "id": "lvl4_lesson_02",
                "title": "綜合闖關",
                "required": True,
                "activities": [
                    listen("sym_m", ["sym_m", "sym_f", "sym_n"], "act_mix_pick_m"),
                    {
                        "type": "tone_pick",
                        "id": "act_mix_tone_3",
                        "audio": {"kind": "tone", "id": "tone_3"},
                        "options": ["tone_2", "tone_3", "tone_4"],
                        "answer": "tone_3",
                    },
                    spell("act_mix_ba1", "再排一次八", "syllable_ba1", [("sym_b", "ㄅ"), ("sym_a", "ㄚ"), ("sym_d", "ㄉ")], ["sym_b", "sym_a"], 1, ["sym_b", "sym_a"]),
                    {
                        "type": "match_drag",
                        "id": "act_mix_match",
                        "prompt": "符號配例字",
                        "drag_mode": "match",
                        "items": [{"id": "sym_b", "label": "ㄅ"}, {"id": "sym_m", "label": "ㄇ"}],
                        "targets": [{"id": "ex_baba", "label": "爸爸"}, {"id": "ex_mama", "label": "媽媽"}],
                        "pairs": {"sym_b": "ex_baba", "sym_m": "ex_mama"},
                    },
                ],
            },
        ],
    }


def dump(path: Path, data: dict) -> None:
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    dump(OUT / "symbols.json", catalog())
    dump(OUT / "level_1_symbols.json", level_1())
    dump(OUT / "level_2_tones.json", level_2())
    dump(OUT / "level_3_spelling.json", level_3())
    dump(OUT / "level_4_mixed.json", level_4())
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
