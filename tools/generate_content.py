# -*- coding: utf-8 -*-
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from content_data_a import DOMAINS_A, WORDS_A, SCENES_A, SCENES_B
from content_data_b import (
    DOMAINS_B, WORDS_B, HIRAGANA_ROWS, KATAKANA_ROWS, VOICED_ROWS,
    VOICED_KATAKANA_ROWS, KEIGO_CATEGORIES, VERB_TABLE, FORM_RULES,
)

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "app" / "assets" / "content" / "curriculum.json"
OUT.parent.mkdir(parents=True, exist_ok=True)

domains = []
for d in DOMAINS_A + DOMAINS_B:
    did, name, group, icon, tip = d
    domains.append({"id": did, "name": name, "group": group, "icon": icon, "tip": tip, "sceneCount": 0})

domain_by_id = {d["id"]: d for d in domains}
words = []
for group in (WORDS_A, WORDS_B):
    for did, items in group.items():
        for idx, (kanji, kana, cn) in enumerate(items, 1):
            words.append({
                "id": f"word:{did}:{idx}", "domainId": did, "kanji": kanji,
                "kana": kana, "cn": cn, "index": idx,
            })

kana = []
script_rows = [
    ("hiragana", "平假名", True, HIRAGANA_ROWS),
    ("hiragana", "平假名·浊音/半浊音", False, VOICED_ROWS),
    ("katakana", "片假名", True, KATAKANA_ROWS),
    ("katakana", "片假名·浊音/半浊音", False, VOICED_KATAKANA_ROWS),
]
for script, script_name, basic, rows in script_rows:
    for row, items in rows.items():
        for kana_char, romaji in items:
            kana.append({
                "id": f"kana:{script}:{kana_char}", "script": script, "scriptName": script_name,
                "row": row, "kana": kana_char, "romaji": romaji, "basic": basic,
            })

scenes = []
scene_counters = {}
for s in SCENES_A + SCENES_B:
    did, title, level, f_jp, f_cn, f_ctx, c_jp, c_cn, c_ctx, note = s
    scene_counters[did] = scene_counters.get(did, 0) + 1
    sid = f"scene:{did}:{scene_counters[did]}"
    is_func = did.startswith("f")
    domain_name = "综合功能" if is_func else domain_by_id[did]["name"]
    if did == "d36":
        f_style, f_label = "方言 · 地域变体", "方言路线"
        c_style, c_label = "标准语", "标准语路线"
    elif did == "d35":
        f_style, f_label = "书面/正式语体", "正式路线"
        c_style, c_label = "口语/随意语体", "口语路线"
    else:
        f_style, f_label = "敬语/礼貌路线", "礼貌路线"
        c_style, c_label = "普通/随意路线", "随意路线"
    scenes.append({
        "id": sid, "domainId": did, "domainName": domain_name, "title": title, "level": level,
        "formal": {"jp": f_jp, "cn": f_cn, "context": f_ctx, "style": f_style, "label": f_label},
        "casual": {"jp": c_jp, "cn": c_cn, "context": c_ctx, "style": c_style, "label": c_label},
        "note": note,
    })
    if not is_func:
        domain_by_id[did]["sceneCount"] += 1

payload = {
    "meta": {
        "name": "言路 KotobaPath", "version": "0.3.0-seed",
        "reviewStatus": "draft-needs-native-review",
        "note": "种子内容由 AI 编写，正式发布前需日语教师/母语编辑逐条审核，尤其是敬语、方言、医疗、法律与灾害场景。",
        "domainCount": len(domains), "sceneCount": len(scenes),
        "wordCount": len(words), "kanaCount": len(kana),
    },
    "domains": domains, "scenes": scenes, "words": words, "kana": kana,
    "keigoCategories": KEIGO_CATEGORIES, "verbs": VERB_TABLE, "formRules": FORM_RULES,
}
OUT.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"wrote {OUT} domains={len(domains)} scenes={len(scenes)} words={len(words)} kana={len(kana)}")
from collections import Counter
print(Counter(s["domainId"] for s in scenes))
