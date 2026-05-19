---
description: "超级方案产物：把方案或设计文档转成由概览到详细设计的多页 HTML 文档集"
argument-hint: "[文件|URL|prompt:<文本>|留空以使用对话上下文] [--output html|feishu] [--depth overview|full]"
---

# Ultra-Plan Artifact

## 说明

ultra-plan 是三个命令中信息密度最高的。
它默认产出多页 HTML Bundle（`index.html` + 子页面），
因为「从概设到详设」天然是多个读者任务的叠加。

- `--depth overview`：只生成 `index.html`（执行摘要 + 架构概述）
- `--depth full`（默认）：生成完整 Bundle

## CRITICAL BEHAVIORAL RULES

1. 严格按步骤顺序执行。
2. 每步输出写入 `.artifact/` 文件。
3. 失败立即停止。
4. 只使用本插件内置 agent。

## 输入解析

同 explain（file/url/prompt/context 四种源）。额外解析：
- `--depth` 标志，默认 `full`

确保 `.artifact/` 和 `.artifact/bundle/` 存在。

## Step 1: 内容获取

- **file**：读取文件，写入 `.artifact/00-raw.md`
- **url**：使用 `mcp__jina-mcp-server__read_url` 抓取，写入 `.artifact/00-raw.md`
- **context**：提取整个对话中所有设计决策、需求、约束、技术选型，写入 `.artifact/00-raw.md`
- **prompt**：使用 Task 工具，`subagent_type: "general-purpose"`：
  ```
  执行以下用户提示，并将完整结果以 Markdown 形式输出。结果将作为后续计划 artifact 的素材，需要覆盖问题陈述、目标、架构、详细设计、实施步骤、风险、验收等维度（不必全有，但越完整越好）。

  用户提示：
  [source 文本原样]

  将最终结果写入 .artifact/00-raw.md，不要写其他文件。
  ```
  等 Task 完成后再继续 Step 2。

## Step 2: 内容分析

使用 Task 工具，`subagent_type: "content-analyzer"`。输出 `.artifact/01-analysis.json`。

## Step 3: 构建计划型 IR

使用 Task 工具，`subagent_type: "plan-architect"`：

```
读取 .artifact/00-raw.md 和 .artifact/01-analysis.json。
参考 plan-patterns Skill。

写入 .artifact/02-ir.md：

# PLAN IR: [topic]

## executive_summary
[问题陈述、目标、范围、非目标、关键决策]

## architecture_overview
[系统边界、核心组件列表、组件关系、外部依赖]
[组件图：节点列表 + 连接关系，用于渲染架构图 SVG]

## detailed_design
[按模块展开：API 契约、数据模型、核心流程、关键算法、配置项]
[序列图：参与者列表 + 消息序列，用于渲染时序图]

## implementation_plan
[分阶段：Phase 名称、目标、任务列表、里程碑、依赖关系]
[甘特结构：阶段 + 时间跨度估算]

## risks
[风险列表：描述、概率(H/M/L)、影响(H/M/L)、缓解策略]

## verification
[验收标准（checkboxes）、测试策略、上线条件、回滚标准]

## decisions_log
[决策记录 ADR 列表：决策内容、背景、备选方案、理由]
```

## Step 4: 渲染输出

### 若 html (full)

**在单次响应中并行启动 5 个渲染 Task**：

**Task 4a** — `html-renderer`:
```
渲染 index.html（执行摘要 + 导航中心），内容来自 IR 的 executive_summary。
包含：问题陈述卡片、目标列表、范围/非目标、导航卡片（链接至各子页面）、
      推荐阅读顺序、关键决策摘要。
输出到 .artifact/bundle/index.html
```

**Task 4b** — `html-renderer`:
```
渲染 architecture.html（系统架构页），内容来自 IR 的 architecture_overview。
包含：系统边界图（inline SVG C4 风格）、组件职责表、外部依赖清单、数据流说明。
输出到 .artifact/bundle/architecture.html
```

**Task 4c** — `html-renderer`:
```
渲染 detailed-design.html（详细设计页），内容来自 IR 的 detailed_design。
包含：模块 tabs 切换、API 契约表格、时序图（inline SVG）、数据模型 ER 图（inline SVG）。
输出到 .artifact/bundle/detailed-design.html
```

**Task 4d** — `html-renderer`:
```
渲染 impl-plan.html（实施计划页），内容来自 IR 的 implementation_plan。
包含：阶段卡片（含进度条样式）、任务 checklist、依赖关系图（inline SVG）、
      里程碑时间线。
输出到 .artifact/bundle/impl-plan.html
```

**Task 4e** — `html-renderer`:
```
渲染 risks-verification.html（风险与验收页），
内容来自 IR 的 risks + verification + decisions_log。
包含：风险矩阵热力图（CSS Grid）、验收标准 checklist、ADR 手风琴列表。
输出到 .artifact/bundle/risks-verification.html
```

**等待所有 Task 完成后**，再启动 Task 4f：

**Task 4f** — `bundle-architect`:
```
读取 .artifact/bundle/ 下所有 HTML 文件。
为每个文件注入统一的顶部导航栏（含各子页面链接）。
确保 index.html 中的导航卡片链接正确。
验证所有内部链接可达。
输出完整 Bundle 路径：.artifact/bundle/
```

### 若 html (overview)

只渲染 `index.html` + `architecture.html`（两页），同样调用 `bundle-architect` 注入导航。

### 若 feishu

使用 Task 工具，`subagent_type: "feishu-renderer"`：
```
读取 .artifact/02-ir.md，参考 feishu-blocks-api Skill。
按飞书多级文档结构创建：
- 父文档：执行摘要 + 导航
- 子文档1：系统架构
- 子文档2：详细设计
- 子文档3：实施计划
- 子文档4：风险与验收
返回父文档 URL。
```

## Step 5: 质量检查

验证 Bundle 完整性：
- `index.html` 存在且包含所有子页面链接
- 所有子页面文件存在且非空
- 无外部 CDN 依赖
- 输出 `.artifact/bundle/index.html` 的绝对路径
