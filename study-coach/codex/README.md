# codex coach plugin

这个目录现在只保留一套 `skills/`，同时提供一个交互式安装脚本。

```text
codex/
├── install.sh
└── skills/
    ├── study-coach/
    │   ├── SKILL.md
    │   ├── guides/
    │   ├── references/
    │   └── related-skills/
    ├── learning-plan/
    ├── exercise-generator/
    └── practice-breakdown/
```

## 目录说明

- `skills/`
  - 唯一保留的技能目录。
  - `study-coach/` 自带 `guides/`、`references/` 和 `related-skills/`，单独安装也能工作。
- `install.sh`
  - 交互式安装脚本。
  - 支持用户选择安装哪些技能。
  - 支持 `all` / `full` 一次安装全部。
  - 支持安装到项目级或用户级。

## 安装方式

运行：

```bash
bash install.sh
```

先选择：

1. plugin：`study-coach`
2. 工具：`codex`

脚本会交互式询问：

1. 安装哪些技能
2. 安装级别
   - 项目级：安装到启动安装器时所在目录的 `.codex/skills/`
   - 用户级：安装到 `${CODEX_HOME:-$HOME/.codex}/skills/`
3. 是否确认安装

如果已经在 `study-coach/codex/` 目录，也可以直接运行：

```bash
bash install.sh
```

## 直接安装的技能

- `study-coach`
- `learning-plan`
- `exercise-generator`
- `practice-breakdown`
