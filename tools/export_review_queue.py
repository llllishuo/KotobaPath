# -*- coding: utf-8 -*-
"""Export review worksheets for Japanese teachers / native editors.

The app content remains 'draft-needs-native-review' until a human reviewer
fills in the review columns and their findings are applied deliberately.
"""
import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONTENT = ROOT / "app" / "assets" / "content"
OUT = ROOT / "review"
OUT.mkdir(exist_ok=True)

curriculum = json.loads((CONTENT / "curriculum.json").read_text(encoding="utf-8"))
dialogues = json.loads((CONTENT / "dialogues.json").read_text(encoding="utf-8"))
domains = {d["id"]: d["name"] for d in curriculum["domains"]}


def write_csv(name, header, rows):
    path = OUT / name
    with path.open("w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"wrote {path} rows={len(rows)}")


scene_header = [
    "scene_id", "domain", "title", "level", "route", "context",
    "japanese", "chinese", "teaching_note",
    "review_status", "reviewer", "review_date", "comment",
]
scene_rows = []
for s in curriculum["scenes"]:
    for route, key in (("礼貌/敬语路线", "formal"), ("普通/随意路线", "casual")):
        v = s[key]
        scene_rows.append([
            s["id"], s["domainName"], s["title"], s["level"], route,
            v["context"], v["jp"], v["cn"], s["note"],
            "pending", "", "", "",
        ])
write_csv("场景审校表.csv", scene_header, scene_rows)

word_header = ["word_id", "domain", "kanji", "kana", "chinese", "review_status", "reviewer", "review_date", "comment"]
word_rows = []
for w in curriculum["words"]:
    word_rows.append([
        w["id"], domains.get(w["domainId"], w["domainId"]), w["kanji"], w["kana"], w["cn"],
        "pending", "", "", "",
    ])
write_csv("词汇审校表.csv", word_header, word_rows)

dialogue_header = [
    "dialogue_id", "domain", "title", "level", "style", "turn_no",
    "speaker", "japanese", "chinese", "correct_answer", "alternatives",
    "review_status", "reviewer", "review_date", "comment",
]
dialogue_rows = []
for d in dialogues["dialogues"]:
    for i, t in enumerate(d["turns"], 1):
        correct = next(c["text"] for c in t["choices"] if c["correct"])
        alternatives = " / ".join(c["text"] + "：" + c["feedback"] for c in t["choices"] if not c["correct"])
        dialogue_rows.append([
            d["id"], domains.get(d["domainId"], "综合"), d["title"], d["level"], d["style"], i,
            t["speaker"], t["jp"], t["cn"], correct, alternatives,
            "pending", "", "", "",
        ])
write_csv("对话审校表.csv", dialogue_header, dialogue_rows)

guide = fr"""# 言路 KotobaPath 内容审校说明

生成时间：2026-12-25（Asia/Shanghai）

本目录中的 CSV 是给日语教师 / 母语编辑使用的**审校工作表**，不是已完成的审校结果。当前应用内所有场景、词汇、对话仍标记为 `draft-needs-native-review`。

## 待审数量

- 场景单元：{len(curriculum['scenes'])}（每条含礼貌路线 + 随意路线，共 {len(scene_rows)} 行）
- 词汇：{len(curriculum['words'])} 行
- 多轮情景对话：{len(dialogues['dialogues'])} 段，{len(dialogue_rows)} 轮

## 每行怎么填

- `review_status`：`approved`（可直接使用）/ `needs-change`（需修改）/ `rejected`（删除或重写）
- `reviewer`：审校人姓名或代号
- `review_date`：YYYY-MM-DD
- `comment`：问题与建议；涉及敬语、方言、医疗、法律、灾害时必须写明依据或替换说法

## 必须重点检查

1. **敬语方向**：尊敬語抬高“谁”、謙譲語Ⅰ抬高“动作朝向谁”、謙譲語Ⅱ是丁重語，不把自方人员对外抬得过高。
2. **关系与场合**：上下、亲疏、内外（ウチ・ソト）、公开/私下、媒介；礼貌路线与随意路线是否符合设定对象。
3. **自然度与翻译**：中文是否准确、是否有多余/缺少信息；对话能否顺着上一轮自然接下去。
4. **可接受答案**：中文提示是否足够唯一；是否存在同样自然却被标成错误的选择；错误反馈是否解释清楚。
5. **高风险内容**：医疗、用药、法律、灾害、诈骗、消费合同必须由有资质/有经验者复核，避免把语言练习当作专业建议。
6. **方言与媒体语**：是否标注了地域/圈层边界；是否先作为听辨材料而不是通用模板。
7. **朗读与音频**（后续）：读音、重音、停顿、语调、敬语语气是否匹配场景。

## 应用内审校（Windows / Android）

1. 打开「我的学习」→「内容与审核」→「本地审校模式」。
2. 逐条打开场景、对话或词汇，阅读日语参考与教学提示，选择「待审 / 通过 / 需修改」，填写具体意见并保存。
3. 在页面右上角导出审校 JSON；它会同时复制到剪贴板并写入应用本机数据目录的 `kotobapath_review.json`。
4. 把导出的 JSON 交给开发者，运行：

```powershell
python tools/apply_review.py path\to\kotobapath_review.json
```

脚本会校验条目 ID 与状态，生成 `review/review_status.json` 和 `review/审校结果摘要.md`；未填写的条目自动保持 `pending`，不会修改课程 JSON，也不会把未审内容标为通过。当前仓库附带的 `review_status.json` 是“全部待审”的初始快照。

## 审校后如何回写

把填写后的 CSV 或导出的 JSON 返回给开发者。审校结果不会自动发布：需逐条核对差异、更新对应 JSON 内容，再重新运行测试与构建。任何未填写的行继续按 `pending` 处理，不要默认视为通过。
"""
(OUT / "审校说明.md").write_text(guide, encoding="utf-8")
print(f"wrote {OUT / '审校说明.md'}")
print(f"summary scenes={len(curriculum['scenes'])} words={len(curriculum['words'])} dialogues={len(dialogues['dialogues'])} turns={len(dialogue_rows)}")
