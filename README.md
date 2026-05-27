# know-me

> 一个 Cursor Agent Skill，让 agent 在持续对话中沉淀对你的认知模型（认知边界 / 思考方式 / 逻辑特点 / 词汇 / 沟通偏好 / 价值取向 / 情绪节奏 / 当前目标 / 反模式黑名单），并在每次回答前用它对齐 *用词、结构、深度、形式*。

---

## 目录结构

```
know-me-skill/                       # 本仓库 = skill 的源码仓库
├── README.md                        # 本文件
├── deploy.sh                        # 一键软链到 ~/.cursor/skills/
└── skills/
    └── know-me/                     # 实际的 skill 内容（兼容 npx skills CLI 自动发现）
        ├── SKILL.md                 # 主指令：OBSERVE → APPLY → UPDATE 三阶段
        ├── profile.template.md      # 画像模板（仓库内，公开）
        ├── profile.md               # 你的真实画像（本地生成，已 .gitignore）
        ├── dimensions.md            # 9 维度详细定义
        ├── signals.md               # 信号识别规则（强/中/弱 + 反误判）
        └── update-protocol.md       # 更新协议（证据驱动、置信度、变更日志）
```

---

## 设计要点

| 设计选择 | 取值 | 理由 |
|---|---|---|
| 作用范围 | personal（跨项目） | 用户画像应跨所有项目积累 |
| 触发方式 | 全局 AGENTS.md rule | 每次对话都必须加载，不能漏 |
| 更新时机 | 强信号驱动 | 防止噪音污染画像 |
| 透明度 | 简短注记 | 不打扰，但用户可知晓 |
| 数据格式 | markdown + 表格 | agent 可直接读写，人也能改 |

---

## 安装

### 方式 0：用 `npx skills` 一键安装（推荐给别人使用）

```bash
# 全局安装到 ~/.cursor/skills/、~/.claude/skills/ 等
npx skills add mrzhang/know-me-skill -g

# 或只列出不安装
npx skills add mrzhang/know-me-skill --list
```

> 安装后会自动把 `skills/know-me/` 拷到本机对应 agent 的 skill 目录。

### 方式 A：软链（本仓库本地开发，改了立即生效）

```bash
bash deploy.sh
```

或手动：

```bash
mkdir -p ~/.cursor/skills
ln -s "$(pwd)/skills/know-me" ~/.cursor/skills/know-me
```

### 方式 B：拷贝（不会随仓库变动）

```bash
mkdir -p ~/.cursor/skills
cp -R skills/know-me ~/.cursor/skills/know-me
```

### 首次启动 profile.md

仓库内只有模板 `profile.template.md`（真实画像 `profile.md` 已 `.gitignore`）。
首次安装后：

```bash
cp ~/.cursor/skills/know-me/profile.template.md ~/.cursor/skills/know-me/profile.md
```

之后 agent 会自动按强信号更新它。

---

## 让 skill 每次对话都被加载

在 `~/.cursor/AGENTS.md`（全局）追加：

```markdown
## know-me

Always load and follow the `know-me` skill at the start of every conversation
with this user. Read `~/.cursor/skills/know-me/profile.md` first; apply the
4-point self-check from `SKILL.md` before answering; update the profile only
on strong signals as defined in `signals.md` and `update-protocol.md`.
```

> 没有全局 `AGENTS.md` 就新建一个。这是 Cursor 识别的全局 agent 指令文件。

---

## 第一次跑通的预期效果

1. 第 1 轮对话：agent 读到几乎空的 `profile.md`，进入冷启动，主动观察 2–3 个最明显的信号。
2. 第 N 轮：`profile.md` 已经有 5–10 条带证据的结论，回答开始明显贴合你的风格。
3. 任何时候：你可以手动打开 `profile.md` 编辑、删除、调整置信度——agent 下次会读到新版。

---

## 安全 / 隐私

- 仓库里**只有** `profile.template.md`（公开），真实 `profile.md` 已经在 `.gitignore` 里，永远不会被提交。
- `profile.md` 只在本机 `~/.cursor/skills/know-me/`（软链则等于本仓库 `skills/know-me/profile.md`，但被 git 忽略）。
- 同步多设备建议：另起一个 **private** git 仓库放 `profile.md`，与本仓库解耦。

---

## 后续可扩展

- `scripts/inspect.py`：把 profile.md 渲染成可视化报表
- `scripts/diff-since.py`：看最近 N 天画像怎么变了
- 多用户画像（如果一个 agent 服务多人）
- 跨设备同步策略（git private repo / iCloud / Dropbox）
