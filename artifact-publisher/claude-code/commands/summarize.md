---
description: "摘要产物：把文件、URL 或对话上下文凝练为结构化摘要产物"
argument-hint: "[文件|URL|prompt:<文本>|留空以使用对话上下文] [--output html|feishu] [--focus key-points|evidence|actions]"
---

# Summarize Artifact

## CRITICAL BEHAVIORAL RULES

1. 严格按步骤顺序执行，不跳步。
2. 每步必须将输出写入 `.artifact/` 文件，不依赖上下文记忆。
3. 失败立即停止，告知用户，询问如何处理。
4. 只使用本插件内置 agent，`subagent_type` 仅用插件 agents 或 `general-purpose`。

## 输入解析

解析 `$ARGUMENTS`（**优先级从高到低**，支持 file/url/prompt/context 四种源）：
- 以 `prompt:` 开头 → `source_type=prompt`，剩余文本为提示
- file 路径（以 `/` 或 `./` 开头，或包含扩展名）→ `source_type=file`
- `http://` 或 `https://` 开头 → `source_type=url`
- 为空或仅 `--output` 标志 → `source_type=context`
- 解析 `--output`（默认 `html`）和 `--focus`（默认 `key-points`）

确保 `.artifact/` 存在。

## Step 1: 内容获取

- **file**：读取文件，写入 `.artifact/00-raw.md`
- **url**：使用 `mcp__jina-mcp-server__read_url` 抓取，写入 `.artifact/00-raw.md`
- **context**：提取对话中所有关键信息点（决策、结论、事实、引用），写入 `.artifact/00-raw.md`
- **prompt**：使用 Task 工具，`subagent_type: "general-purpose"`：
  ```
  执行以下用户提示，并将完整结果以 Markdown 形式输出。结果将作为后续摘要 artifact 的素材，需要包含足够的细节、来源、数据以便后续提炼 TL;DR。

  用户提示：
  [source 文本原样]

  将最终结果写入 .artifact/00-raw.md，不要写其他文件。
  ```
  等 Task 完成后再继续 Step 2。

## Step 2: 内容分析

使用 Task 工具，`subagent_type: "content-analyzer"`（同 explain Step 2）。
输出写入 `.artifact/01-analysis.json`。

## Step 3: 构建总结型 IR

使用 Task 工具，`subagent_type: "summary-architect"`：

```
读取 .artifact/00-raw.md 和 .artifact/01-analysis.json。
参考 summary-patterns Skill。
focus: [key-points|evidence|actions]

写入 .artifact/02-ir.md：

# SUMMARY IR: [topic]

## tldr
[核心结论，句数按 complexity：simple=3、medium=4-5、complex=5-6]

## key_findings
[关键发现，下限按 complexity：simple≥5、medium≥8、complex≥12，无上限。每条含：标题、说明、来源引用（如有）、重要性: high|medium|low]

## evidence_table（若 source_type=url，保留来源可追溯性）
[来源 URL、发现点、可信度评估]

## action_items（若 --focus=actions 或内容中有明显行动建议）
[行动项列表，含优先级]

## open_questions
[内容中未解答的问题或需要进一步调查的点]
```

## Step 4: 渲染输出

### 若 html

使用 Task 工具，`subagent_type: "html-renderer"`：

```
读取 .artifact/02-ir.md，参考 html-design-system Skill。
按 summarize 模板渲染：

布局结构：
┌─────────────────────────────────────┐
│  TL;DR 卡片（置顶，强调色背景）        │
├─────────────────────────────────────┤
│  关键发现列表（图标+重要性标签）        │
├──────────────┬──────────────────────┤
│  来源/证据表  │  可信度评分            │
├─────────────────────────────────────┤
│  行动建议（若有，checklist 样式）      │
├─────────────────────────────────────┤
│  待解问题（折叠，默认收起）            │
└─────────────────────────────────────┘

要求：
- 单文件，CSS/JS 全部内嵌，无外部依赖
- UTF-8，中文完整
- 响应式
- 输出到 .artifact/summary-[topic-slug].html
```

### 若 feishu

使用 Task 工具，`subagent_type: "feishu-renderer"`（同 explain）。

## Step 5: 质量检查

参考 `output-quality` Skill。输出绝对路径或飞书 URL。
