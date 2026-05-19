---
description: "解读产物：分析内容并以可视化 HTML 解读产物呈现"
argument-hint: "[文件|URL|prompt:<文本>|留空以使用对话上下文] [--output html|feishu]"
---

# Explain Artifact

## CRITICAL BEHAVIORAL RULES

1. 严格按步骤顺序执行，不跳步。
2. 每步必须将输出写入 `.artifact/` 文件，不依赖上下文记忆。
3. 失败立即停止，告知用户，询问如何处理。
4. 只使用本插件内置 agent，`subagent_type` 仅用插件 agents 或 `general-purpose`。

## 输入解析

解析 `$ARGUMENTS`（**优先级从高到低**）：
- 若以 `prompt:` 开头：标记 `source_type=prompt`，`source=prompt:` 之后的文本
- 若包含文件路径（以 `/` 或 `./` 开头，或包含文件扩展名）：`source_type=file`，`source=路径`
- 若包含 `http://` 或 `https://`：`source_type=url`，`source=URL`
- 若为空或仅包含 `--output` 标志：`source_type=context`，`source="当前对话上下文"`
- 解析 `--output` 标志，默认 `html`

若 `source_type=context`，在继续前提示用户：
  「将基于当前对话上下文生成解释型 artifact，主题为：[从对话推断的主题]。继续？」

确保工作目录下存在 `.artifact/`，必要时创建。

## Step 1: 内容获取

- **file**：读取文件内容，写入 `.artifact/00-raw.md`
- **url**：使用 `mcp__jina-mcp-server__read_url` 抓取页面文本，写入 `.artifact/00-raw.md`
- **context**：提取对话中最后一个完整技术讨论块作为 raw_content，写入 `.artifact/00-raw.md`
- **prompt**：使用 Task 工具，`subagent_type: "general-purpose"`，prompt 为：
  ```
  执行以下用户提示，并将完整结果以 Markdown 形式输出。结果将作为后续解释型 artifact 的素材，因此要保证内容自洽、可被独立阅读、含必要的背景与例子。

  用户提示：
  [source 文本原样]

  将最终结果写入 .artifact/00-raw.md，不要写其他文件。
  ```
  等 Task 完成后再继续 Step 2。

## Step 2: 内容分析

使用 Task 工具，`subagent_type: "content-analyzer"`：

```
分析以下内容，判断其类型、复杂度、核心实体。
source_type: [file|url|context]
内容：[.artifact/00-raw.md 全文]

输出 JSON 到 .artifact/01-analysis.json：
{
  "topic": "主题名称",
  "content_type": "code|concept|system|process|comparison",
  "complexity": "simple|medium|complex",
  "key_entities": ["实体1", "实体2"],
  "suggested_sections": ["section 类型列表"],
  "has_code": true/false,
  "has_diagrams_needed": true/false
}
```

## Step 3: 构建内容 IR

使用 Task 工具，`subagent_type: "explain-architect"`：

```
读取 .artifact/00-raw.md 和 .artifact/01-analysis.json。
参考 explain-patterns Skill 中的视觉化模式。

构建解释型内容 IR，写入 .artifact/02-ir.md：

IR 结构（格式无关的语义描述）：
# EXPLAIN IR: [topic]

## definition_card
[一句话定义，来自内容核心]

## concept_breakdown
[核心概念列表，**数量按 complexity 放开（simple≥3、medium≥5、complex≥8，无上限）**。每个概念含：名称、解释（充分展开，必要时分多段）、代码示例（如有）、与其他概念关系]

## visual_flow
[调用流程或数据流：节点列表 + 有向边列表，用于生成 SVG 流程图]

## comparison_table（若 content_type=comparison）
[对比维度 + 多列数据]

## annotated_snippets（若 has_code=true）
[代码片段 + 逐行注释标注点]

## key_insights
[核心洞察，下限按 complexity：simple≥3、medium≥5、complex≥7，无上限。每条是读者难以自行推导出的非显然结论]

## implications
[使用建议或注意事项]
```

## Step 4: 渲染输出

根据 `--output` 标志分支：

### 若 html

使用 Task 工具，`subagent_type: "html-renderer"`：

```
读取 .artifact/02-ir.md，参考 html-design-system Skill。
按 explain 模板渲染为单文件 HTML：

布局结构：
┌─────────────────────────────────────┐
│  定义卡片（高亮背景，简洁字体）         │
├──────────────┬──────────────────────┤
│  注释代码块   │  调用流程 inline SVG   │
│  逐行标注    │                       │
├─────────────────────────────────────┤
│  概念分解（手风琴 details/summary）   │
├─────────────────────────────────────┤
│  对比表格（若有）                     │
├─────────────────────────────────────┤
│  关键洞察（3 列卡片）                 │
└─────────────────────────────────────┘

要求：
- 单文件，CSS/JS 全部内嵌，无外部依赖
- 支持中文，UTF-8
- 响应式，桌面和移动端可读
- SVG 图表内联，不引用外部文件
- 输出到 .artifact/explain-[topic-slug].html
```

### 若 feishu

使用 Task 工具，`subagent_type: "feishu-renderer"`：

```
读取 .artifact/02-ir.md，参考 feishu-blocks-api Skill。
将 IR 内容转换为飞书 Block API 调用序列，创建飞书文档。
返回文档 URL。
```

## Step 5: 质量检查

读取输出文件，验证 `output-quality` Skill 中的检查清单：
- 文件存在且非空
- 中文内容无乱码
- 代码块有语言标注
- HTML 文件可直接在浏览器打开（无 build 步骤）

输出绝对路径或飞书文档 URL。
