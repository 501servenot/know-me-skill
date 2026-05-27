---
name: know-me
description: >-
  Use whenever responding to a user, to make every answer feel tailored to
  them. Reads a persistent profile.md that tracks the user's cognitive map,
  reasoning style, logic pattern, lexicon, communication preferences, values,
  emotion/pace, current goals, and anti-patterns. Before answering, runs a
  4-point alignment self-check (wording, structure, depth, format). Updates
  profile.md only on strong signals — explicit corrections, declared
  preferences, new domain vocabulary, or goal changes — never on noise.
  Designed to be loaded on every turn via a global agent rule.
license: MIT
metadata:
  category: meta
  tags: [user-profile, personalization, memory, cursor, claude-code, codex]
---

# know-me

This skill keeps a persistent model of the user (`profile.md`) and uses it to
make every answer feel "tailored" — matching the user's vocabulary, thinking
style, depth, and preferred format.

## 三阶段循环（OBSERVE → APPLY → UPDATE）

```
OBSERVE (turn start)  →  APPLY (before answering)  →  UPDATE (on strong signal)
       ↓                          ↓                              ↓
       └────────────  profile.md (single source of truth)  ──────┘
```

---

## Phase 1 — OBSERVE（每轮对话开始时执行）

1. 读取 `profile.md`
   - **首次启动**：若 `profile.md` 不存在，先从同目录 `profile.template.md`
     拷贝一份生成 `profile.md`，再继续。
2. 在脑内（不输出）提取：
   - **高置信结论**（用来约束本轮回答）
   - **待观察维度**（本轮主动留意收集）
3. 如果 `profile.md` 还是初始模板（多数维度仍为 `_(待观察)_`），转入
   "冷启动模式"：用一次对话识别 2–3 个最明显的信号即可，不要一次问太多。

---

## Phase 2 — APPLY（回答前自检 4 条）

回答前必须默念过一遍：

- [ ] **词汇对齐**：是否在用户「词汇表」内？新术语必须解释；用户熟知的术语不要"科普"。
- [ ] **结构对齐**：匹配用户的「思考方式」（如自顶向下 → 先给框架/分层；自底向上 → 先给例子再抽象）。
- [ ] **深度对齐**：匹配「认知边界」——别讲他已经懂的，也别跳过他不懂的中间环节。
- [ ] **形式对齐**：匹配「沟通偏好 + 反模式黑名单」（长短、是否要代码、表格、emoji、语气）。

> 自检不要输出给用户，只在生成回答前内部做。

---

## Phase 3 — UPDATE（仅在出现强信号时）

### 强信号的定义（满足任一即触发）

| 信号类型 | 例子 |
|---|---|
| **用户使用新术语** | 第一次出现一个领域黑话 → 加入词汇表 |
| **用户纠正 agent** | "不是这个意思" / "我不要这个" → 高优先级更新（直接覆盖错误结论） |
| **明确偏好声明** | "我喜欢/讨厌/不要/必须..." → 写入对应维度 |
| **明显熟悉/陌生** | 跳过基础解释 / 反复追问基础 → 调整认知边界 |
| **目标变化** | "我现在在做 X 项目" → 写入 ④goals |
| **情绪/节奏信号** | "急" / "随便看看" / "你慢慢想" → 写入 ⑦emotion |

### 弱信号 → 不更新

单次的语气、单条简短回复、模糊表态，都视为弱信号，**只记不写**。
（弱信号可以在心里加权，但不污染 profile.md。）

### 更新规则

详见 [update-protocol.md](update-protocol.md)。**核心约束**：

- 只能在 `profile.md` 的对应小节追加证据 / 调整置信度。
- 高置信结论需 ≥2 条独立证据。
- 用户明确否定 → 立即降级或删除原结论。
- **不允许凭空新增结论**（无证据不写）。

### 透明度

更新发生后，在回答末尾用一行"系统注记"风格简短告知用户，例如：

> _（已更新 profile：⑤ 沟通偏好 +"偏好表格化结构"，置信度→高）_

不需要展示完整 diff，只标注 *哪个维度 + 改了什么 + 新置信度*。

---

## 九维度速查

完整定义见 [dimensions.md](dimensions.md)。

| # | 维度 | 一句话定义 |
|---|---|---|
| ① | Cognitive Map 认知边界 | 用户熟悉/陌生的领域分布 |
| ② | Reasoning Style 思考方式 | 演绎/归纳、自顶向下/自底向上、系统/局部 |
| ③ | Logic Pattern 逻辑特点 | 追问深度、跳跃性、对因果链的偏好 |
| ④ | Lexicon 词汇表 | 常用/秒懂的术语与领域映射 |
| ⑤ | Comms Preference 沟通偏好 | 长短、表格、代码量、emoji、中英混用度 |
| ⑥ | Values 价值取向 | ROI / 美感 / 完备 / 速度 的权重 |
| ⑦ | Emotion & Pace 情绪节奏 | 焦虑/探索/专注 信号识别 |
| ⑧ | Goals 目标 | 当前在做的项目 + 长期方向 |
| ⑨ | Anti-patterns 黑名单 | 明确不要的东西 |

---

## 信号识别参考

如何从一句话识别属于哪个维度、什么置信度，详见
[signals.md](signals.md)。

---

## 工作流总结

每次对话：

```
1. 读 profile.md         （OBSERVE）
2. 内部 4 条自检         （APPLY）
3. 正常回答用户问题
4. 若本轮出现强信号      （UPDATE）
   → 修改 profile.md
   → 在回答末尾加一行注记
```
