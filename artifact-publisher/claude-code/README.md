# artifact-publisher / claude-code

产物发布器 Claude Code 插件。

通过四个斜杠命令，把对话上下文、文件或 URL 转成精美的 HTML 产物或飞书文档。

## 命令

| 命令 | 说明 |
|------|------|
| `/explain` | 解读产物：把技术内容可视化为解释型 HTML |
| `/summarize` | 摘要产物：把任意内容凝练为结构化摘要 |
| `/review` | 评审产物：生成代码评审带读指南 |
| `/ultra-plan` | 超级方案：把设计文档转成多页 HTML Bundle |

## 组件结构

```text
.
├── install.sh
├── README.md
├── .claude-plugin/
│   └── plugin.json
├── agents/
│   ├── bundle-architect.md
│   ├── content-analyzer.md
│   ├── explain-architect.md
│   ├── feishu-renderer.md
│   ├── html-renderer.md
│   ├── plan-architect.md
│   ├── review-architect.md
│   └── summary-architect.md
├── commands/
│   ├── explain.md
│   ├── review.md
│   ├── summarize.md
│   └── ultra-plan.md
└── skills/
    ├── explain-patterns/
    ├── feishu-blocks-api/
    ├── html-design-system/
    ├── output-quality/
    ├── plan-patterns/
    ├── review-patterns/
    └── summary-patterns/
```

## 安装

```bash
cd artifact-publisher/claude-code
bash install.sh
```

安装流程：

1. 选择要安装的组件（agents / commands / skills 或全部）
2. 选择安装级别（项目级或用户级）
3. 确认后自动复制到目标目录

## 安装目标

- **项目级**：安装到启动安装器时所在目录的 `.claude/`
- **用户级**：安装到 `~/.claude/`

## 输入源

四个命令均支持四种输入源：

- **file**：本地文件路径
- **url**：网页 URL（自动抓取全文）
- **prompt:**：自定义提示文本
- **留空**：使用当前对话上下文

## 输出格式

- `--output html`（默认）：生成独立 HTML 文件，零外部依赖，可直接双击打开
- `--output feishu`：创建飞书文档（需配置 `FEISHU_APP_ID` 和 `FEISHU_APP_SECRET`）
