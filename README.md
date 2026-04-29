# vibe-coding-plugins

插件集合仓库，用来分发可安装的 Vibe Coding 插件和对应技能包。

## 当前内容

```text
.
├── install.sh
└── study-coach/
    └── codex/
        ├── install.sh
        ├── README.md
        └── skills/
```

## 安装方式

优先使用仓库根目录安装器：

```bash
bash install.sh
```

安装流程：

1. 选择 plugin
2. 选择工具实现
3. 进入对应工具的二级安装器
4. 选择安装到项目级或用户级

## 当前可用插件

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

- 项目级：安装到启动安装器时所在目录的 `.codex/skills/`
- 用户级：安装到 `${CODEX_HOME:-$HOME/.codex}/skills/`

## 开发说明

- 根目录 `install.sh` 负责枚举 plugin 和工具目录
- 插件目录下的 `install.sh` 负责具体技能安装逻辑
- `.codex/` 和 `.idea/` 已默认忽略，不会进入版本控制
