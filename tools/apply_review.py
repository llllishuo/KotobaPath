# -*- coding: utf-8 -*-
"""Validate an in-app review export and write a review summary.

Usage:
    python tools/apply_review.py review/review_result.json

This script never marks un-reviewed items as approved and never edits the
curriculum JSON. It validates decisions against known scene/dialogue IDs and
writes review/review_status.json plus review/审校结果摘要.md.
"""
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONTENT = ROOT / "app" / "assets" / "content"
REVIEW = ROOT / "review"
VALID_STATUS = {"pending", "approved", "needs-change"}

curriculum = json.loads((CONTENT / "curriculum.json").read_text(encoding="utf-8"))
dialogues = json.loads((CONTENT / "dialogues.json").read_text(encoding="utf-8"))
scene_ids = {s["id"] for s in curriculum["scenes"]}
dialogue_ids = {d["id"] for d in dialogues["dialogues"]}
word_ids = {w["id"] for w in curriculum["words"]}
all_ids = scene_ids | dialogue_ids | word_ids

if len(sys.argv) < 2:
    print("Usage: python tools/apply_review.py <review_result.json>")
    sys.exit(2)

source = Path(sys.argv[1])
if not source.is_absolute():
    source = ROOT / source
if not source.exists():
    print(f"Review file not found: {source}")
    sys.exit(1)

data = json.loads(source.read_text(encoding="utf-8-sig"))
if data.get("version") != 1 or not isinstance(data.get("decisions"), dict):
    print("Invalid review export: expected version=1 and decisions object.")
    sys.exit(1)

errors = []
decisions = data["decisions"]
for key, value in decisions.items():
    if key not in all_ids:
        errors.append(f"Unknown item id: {key}")
        continue
    if not isinstance(value, dict):
        errors.append(f"Decision for {key} is not an object.")
        continue
    if value.get("status") not in VALID_STATUS:
        errors.append(f"Invalid status for {key}: {value.get('status')!r}")
    if not isinstance(value.get("comment", ""), str):
        errors.append(f"Comment for {key} is not a string.")
if errors:
    print("Review export rejected:")
    for e in errors:
        print(" -", e)
    sys.exit(1)

# Every known item without an explicit decision remains pending.
normalized = {}
for key in sorted(all_ids):
    d = decisions.get(key, {})
    normalized[key] = {
        "status": d.get("status", "pending"),
        "comment": (d.get("comment") or "").strip(),
        "updatedAt": d.get("updatedAt", ""),
    }

scene_counts = Counter(normalized[k]["status"] for k in scene_ids)
dialogue_counts = Counter(normalized[k]["status"] for k in dialogue_ids)
word_counts = Counter(normalized[k]["status"] for k in word_ids)
reviewer = data.get("reviewer", "")
exported_at = data.get("exportedAt", "")

out = {
    "version": 1,
    "contentVersion": data.get("contentVersion", curriculum.get("meta", {}).get("version", "")),
    "reviewer": reviewer,
    "exportedAt": exported_at,
    "validatedAt": "",
    "counts": {
        "scenes": dict(scene_counts),
        "dialogues": dict(dialogue_counts),
        "words": dict(word_counts),
    },
    "decisions": normalized,
}
REVIEW.mkdir(exist_ok=True)
(REVIEW / "review_status.json").write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")

needs = [(k, v["comment"]) for k, v in normalized.items() if v["status"] == "needs-change"]
lines = [
    "# 言路 KotobaPath 审校结果摘要",
    "",
    f"- 审校人：{reviewer or '（未填写）'}",
    f"- 导出时间：{exported_at or '（未知）'}",
    f"- 内容版本：{out['contentVersion']}",
    "",
    "## 统计",
    "",
    f"- 场景：待审 {scene_counts.get('pending', 0)} / 通过 {scene_counts.get('approved', 0)} / 需修改 {scene_counts.get('needs-change', 0)}",
    f"- 对话：待审 {dialogue_counts.get('pending', 0)} / 通过 {dialogue_counts.get('approved', 0)} / 需修改 {dialogue_counts.get('needs-change', 0)}",
    f"- 词汇：待审 {word_counts.get('pending', 0)} / 通过 {word_counts.get('approved', 0)} / 需修改 {word_counts.get('needs-change', 0)}",
    "",
    "> 只有明确标记为 approved 的条目才表示审校人认为通过；未出现在导出文件中的条目仍为 pending。本摘要不会自动修改课程内容。",
    "",
]
if needs:
    lines += ["## 需修改清单", ""]
    for key, comment in needs:
        lines.append(f"- `{key}`：{comment or '（未填写意见）'}")
else:
    lines += ["## 需修改清单", "", "（无）"]
(REVIEW / "审校结果摘要.md").write_text("\n".join(lines) + "\n", encoding="utf-8")

print("Wrote", REVIEW / "review_status.json")
print("Wrote", REVIEW / "审校结果摘要.md")
print("Scene status:", dict(scene_counts))
print("Dialogue status:", dict(dialogue_counts))
print("Word status:", dict(word_counts))
