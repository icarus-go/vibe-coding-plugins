---
description: "评审产物：生成代码评审带读指南（链路 / 分层 / 数据 / 状态机 / 变更叙事）"
argument-hint: "[文件|目录|pr:<编号>|diff|diff:<ref>|prompt:<文本>] [--template trace|layer|data|state|storyline] [--output html|feishu] [--scope full|changes-only]"
---

# Review Artifact

面向 **代码评审** 的产物。**核心目的：带读用户理解 content，而不是审计 content**。
不输出"问题清单"，输出"读懂这段代码的最佳路径"。

按 `--template` 选择不同的精神锚点：

| 模板 | 锚点 | 适用场景 |
|------|------|---------|
| `trace` (默认) | 一条完整执行链路 | 想完整跑通一次请求 / 事件流 |
| `layer` | 架构层次 | 想理解分层职责与边界 |
| `data` | 一个核心数据对象 | 想抓住核心名词的生命周期 |
| `state` | 状态机 | 工作流 / 会话 / 长生命周期对象 |
| `storyline` | 变更叙事 | 仅 PR / diff，理解"这次改动是什么故事" |

每个模板的 IR 骨架见 `review-patterns` Skill。

## CRITICAL BEHAVIORAL RULES

1. 严格按步骤顺序执行，不跳步。
2. 每步输出写入 `.artifact/` 文件，不依赖上下文记忆。
3. 失败立即停止。
4. 只使用本插件内置 agent 或 `general-purpose`。
5. **每条结论必须挂 `file:line` 锚**——无法定位的论断必须剔除或显式标注「全局观察 (no anchor)」。
6. **不下结论，带读理解**——不写"这里有 bug"，写"这里的逻辑是 X，所以读者评审时需要确认 Y"。

## 输入解析

解析 `$ARGUMENTS`（**优先级从高到低**）：
- `prompt:<text>` → `source_type=prompt`
- `pr:<num>` 或 `pr:<owner/repo>#<num>` → `source_type=pr`
- `diff:<ref>` → `source_type=diff`，比较 `<ref>..HEAD`
- 仅 `diff` 关键字 → `source_type=diff`，比较 `git diff HEAD`
- 文件 / 目录 → `source_type=file_or_dir`
- 解析：
  - `--template`（默认 `trace`）
  - `--output`（默认 `html`）
  - `--scope`（默认 `full`，仅 pr/diff 下生效）

**约束**：`--template storyline` 只能配合 `source_type=pr` 或 `diff`。其他源类型选 `storyline` 时立即停止并提示用户。

确保 `.artifact/` 存在。

## Step 1: 获取代码与变更上下文

写入 `.artifact/00-raw.md`：

- **file_or_dir**：读取文件/目录，含 `git log --oneline -10 -- <path>`
- **pr**：
  ```bash
  gh pr view <num> --json title,body,baseRefName,headRefName,files,additions,deletions
  gh pr diff <num>
  ```
- **diff** / **diff:&lt;ref&gt;**：
  ```bash
  git diff [<ref>..HEAD | HEAD] --stat
  git diff [<ref>..HEAD | HEAD]
  ```
- **prompt**：调用 `general-purpose` 执行用户提示，要求输出被审代码的完整内容

## Step 2: 内容分析

使用 Task 工具，`subagent_type: "content-analyzer"`：

```
分析以下代码 / 变更，输出 .artifact/01-analysis.json。
source_type: [file_or_dir|pr|diff|prompt]
template: [trace|layer|data|state|storyline]

除标准字段外，必须额外输出（review 专用）：
{
  ...
  "review_scope": {
    "files_total": <int>,
    "files_changed": <int>,
    "languages": ["..."],
    "loc_added": <int>,
    "loc_removed": <int>,
    "primary_layers": ["..."]
  },
  "template_hints": {
    // trace 模板专用
    "candidate_entrypoints": [{"name":"...", "anchor":"file:line", "reason":"..."}],
    // layer 模板专用
    "detected_layers": [{"name":"controller|service|repo|...", "files":[...]}],
    // data 模板专用
    "candidate_data_objects": [{"name":"...", "anchor":"file:line", "frequency":<int>}],
    // state 模板专用
    "candidate_state_types": [{"name":"...", "anchor":"file:line", "states":["..."]}],
    // storyline 模板专用（仅 pr/diff）
    "commit_intent_hints": "从 PR title/body/commit msg 推断的意图"
  }
}
```

`template_hints` 中只需输出**对应所选模板**的子字段，其他字段可省略。

## Step 3: 构建 template-specific IR

使用 Task 工具，`subagent_type: "review-architect"`：

```
读取 .artifact/00-raw.md 和 .artifact/01-analysis.json。
参考 review-patterns Skill 中的 [所选 template] 骨架。
template: [trace|layer|data|state|storyline]
scope: [full|changes-only]

按所选 template 的骨架写入 .artifact/02-ir.md。
所有章节必须每条带 file:line 锚（无锚的标注「全局观察 (no anchor)」）。

各 template 必含的通用首章：
## scope_summary
- target、files_total、files_changed、loc_added/removed、涉及层、时间

各 template 必含的通用末章：
## reviewer_questions
带读完成后，读者评审时应问的开放性问题列表（不是"问题清单"，是"建议追问"）。
每条带 file:line 锚指向相关代码位置。
```

## Step 4: 渲染输出

### 若 html

使用 Task 工具，`subagent_type: "html-renderer"`：

```
读取 .artifact/02-ir.md，template: [trace|layer|data|state|storyline]
参考 html-design-system Skill 和 review-patterns Skill 中所选 template 的渲染指南。

左侧导航必含：
- 通用章节区段：scope_summary / reviewer_questions
- template 专属区段（按 review-patterns 中对应模板说明）

主内容布局按 template 分支：
- trace：纵向 step list，每步左侧序号锚、右侧代码原文与"此刻 state"
- layer：自上而下分层卡片，每层折叠子节点
- data：流转时间线，每个节点是"该数据在 file:line 发生的变化"
- state：左 SVG 状态图（含 zoom），右转移表 + 不变量
- storyline：上下双栏 before/after diff，下方 hunk-by-hunk 解读

输出到 .artifact/review-[template]-[topic-slug].html
```

### 若 feishu

使用 Task 工具，`subagent_type: "feishu-renderer"`。

## Step 5: 质量检查

参考 `output-quality` Skill。review 专有检查：
- [ ] 每个 IR 条目都有 `file:line` 锚或显式 `(no anchor)` 标注
- [ ] 没有「问题清单」语气（"这里有 bug"、"建议优化"）——应当是带读语气（"此处的逻辑是 X，评审时确认 Y"）
- [ ] `reviewer_questions` 章节至少 3 条，且每条挂锚
- [ ] template 骨架的章节齐全（按 `review-patterns` Skill 对应模板）

输出绝对路径或飞书 URL。
