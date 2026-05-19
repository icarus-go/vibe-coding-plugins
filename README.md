# vibe-coding-plugins

插件集合仓库，用来分发可安装的 Vibe Coding 插件和对应技能包。

## 当前内容

```text
.
├── install.sh
├── artifact-publisher/
│   └── claude-code/
│       ├── install.sh
│       ├── README.md
│       ├── .claude-plugin/
│       ├── agents/
│       ├── commands/
│       └── skills/
└── study-coach/
    └── codex/
        ├── install.sh
        ├── README.md
        └── skills/
```

## 安装方式

### 方式一：对话内斜杠命令（推荐）

在 Claude Code 对话框中直接输入，先注册 marketplace（只需一次）：

```
/marketplace add vibe-coding-plugins icarus-go/vibe-coding-plugins
```

之后直接安装插件：

```
/plugin add artifact-publisher@vibe-coding-plugins
```

### 方式二：claude CLI

先注册 marketplace（只需一次）：

```bash
claude marketplace add vibe-coding-plugins icarus-go/vibe-coding-plugins
```

之后直接安装插件：

```bash
claude plugin add artifact-publisher@vibe-coding-plugins
```

### 方式二：shell 脚本

使用仓库根目录安装器：

```bash
bash install.sh
```

安装流程：

1. 选择 plugin
2. 选择工具实现
3. 进入对应工具的二级安装器
4. 选择安装到项目级或用户级

## 当前可用插件

### `artifact-publisher / claude-code`

产物发布器 Claude Code 插件，通过四个斜杠命令把对话上下文、文件或 URL 转成精美的 HTML 产物或飞书文档：

- `/explain` — 解读产物（可视化解释型 HTML）
- `/summarize` — 摘要产物（结构化摘要）
- `/review` — 评审产物（代码带读指南）
- `/ultra-plan` — 超级方案（多页 HTML Bundle）

进入插件目录后运行二级安装器：

```bash
cd artifact-publisher/claude-code
bash install.sh
```

### `study-coach / codex`

提供一组面向学习辅导场景的 Codex skills，包括：

- `study-coach`
- `learning-plan`
- `exercise-generator`
- `practice-breakdown`

进入插件目录后，也可以直接运行二级安装器：

```bash
cd study-coach/codex
bash install.sh
```

## 安装目标

### Claude Code 插件（artifact-publisher）

- 项目级：安装到启动安装器时所在目录的 `.claude/`
- 用户级：安装到 `~/.claude/`

### Codex 插件（study-coach）

- 项目级：安装到启动安装器时所在目录的 `.codex/skills/`
- 用户级：安装到 `${CODEX_HOME:-$HOME/.codex}/skills/`

## 开发说明

- 根目录 `install.sh` 负责枚举 plugin 和工具目录
- 插件目录下的 `install.sh` 负责具体安装逻辑
- `.claude/`、`.codex/` 和 `.idea/` 已默认忽略，不会进入版本控制
