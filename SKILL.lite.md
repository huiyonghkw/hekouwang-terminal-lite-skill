---
name: hekouwang-terminal-lite-skill
description: "会勇禾口王·终端工作台（免费版）/ Hekouwang Terminal Lite：安装或迁移 macOS 终端与 .zshrc，iTerm2 社区主题换肤、体检、卸载；含 node-mgr、setup-cli（须 --config）、unlock（叠加专业版 zip）。用户要配终端配色、提示符、字体或接管 .zshrc 时用。安装可联网：官方脚本先下载到临时文件并打印 SHA-256，仅 HKW_ASSUME_YES=1 执行；CN=1 走清华/Gitee 镜像。Agent 推荐写操作先 --dry-run/--plan；用户明确执行时可直接写盘（theme/sync/update/doctor --fix 等）。会改 defaults、iTerm2、Ghostty 基础配置、starship、git include；可选装 VS Code/Cursor 主题扩展。多终端批量同色、光学、场景、工作区、色板推导、跟随系统在专业版 hekouwang-terminal-skill。不用于与终端配色无关的普通编码。"
allowed-tools:
  - Bash
  - Read
  - Edit
  - Glob
  - Grep
metadata:
  version: 3.0.18
  displayName: 会勇禾口王·终端工作台（免费版）
  openclaw:
    requires:
      bins:
        - bash
        - zsh
        - python3
        - curl
        - git
---

# 会勇禾口王·终端工作台（免费版）

> **定位**：免费版 Agent 操作协议。人类看 [`README.md`](README.md)；深手册看 [`docs/manual.zh-CN.md`](docs/manual.zh-CN.md)。
> **英文名**：Hekouwang Terminal Lite · Skill 名：`hekouwang-terminal-lite-skill`
> **专业版**：`hekouwang-terminal-skill`（另一名字，装一个不会覆盖另一个）。

`<skill>` = 本文件所在目录。

## Agent 协议

1. 先 `./scripts/doctor.sh --status`（只读）；已有自定义 `.zshrc` 先 `./scripts/migrate.sh`，禁止直接 `./scripts/install.sh`。默认 doctor 不执行 shell 启动配置；`--profile` 也只做 `zsh -n` 静态语法检查，不执行配置。
2. **推荐**换肤先 `./scripts/theme.sh --plan <name>`、安装/卸载先 `--dry-run`；用户明确要求执行时，命令本身可直接写盘（不必先跑过 plan）。
3. 改色板只改源再生成；禁手改生成物。
4. Node 管理器只留一个（`node-mgr.sh` 会改 shell 片段）。
5. **本包是免费版**：不要承诺多终端批量同色、光学校准、场景、工作区、色板推导、跟随系统深浅色；那些能力在专业版里，本包没有对应命令。Lite **仍会**部署/清理 Ghostty 基础配置与可选编辑器主题扩展（见下节）。
6. `install.sh` 默认只下载安装脚本、不执行；用户明确同意联网时才加 `HKW_ASSUME_YES=1`。`CN=1` 时改走清华 TUNA / Gitee 镜像拉取（仍先落盘并打印 SHA-256）。失败与续跑规则见下节。
7. `setup-cli.sh` 必须带 `--config <路径>`；只改该文件的 `theme` 字段并先备份；`--apply` 才落盘。禁止扫描、猜测任何 CLI 配置目录。
8. **装完要验收**：`./scripts/doctor.sh --status` 的关键行不再显示「未部署 / not deployed」（中文输出是 `—（尚未部署）`）；`./scripts/theme.sh --preview <主题>` 能渲染完整终端。别在只有安装退出码为 0 时就报告完成。

## 写操作与外部影响

装、卸、同步、修复会改动下列位置。用户要执行时，先说明范围再动手。

- **联网**：官方安装脚本先下载到临时文件并打印 SHA-256，仅 `HKW_ASSUME_YES=1` 时执行；Homebrew / oh-my-zsh 失败中止，Shell Integration 未执行时保留文件并继续后续步骤。`CN=1` 启用国内镜像（清华 brew 瓶、Gitee oh-my-zsh），不改变「先下载再确认」闸门。
- **brew**：装 iTerm2、字体与命令行包，实际装上的记入 `~/.config/hekouwang-terminal/installed-brew.txt`，卸载只按这份清单来。
- **系统与配置**：`defaults` 的 `ApplePressAndHoldEnabled`、iTerm2 偏好、`~/.config/ghostty/config`（Lite 基础配置，不是多终端批量同色）、`~/.config/starship.toml`、`~/.gitconfig` 的 `include.path`；非本工具生成的文件先备份。Ghostty 的 `ssh-terminfo` 会在首次 SSH 登录时向远端 `~/.terminfo` 写 `xterm-ghostty`。
- **可选**：`HKW_ATUIN_IMPORT=1` 把已有 shell 历史导入 atuin（默认不导入）；检测到 VS Code / Cursor 时安装本工具主题扩展，并替换同名的旧版本目录。
- **`unlock.sh`**：可选把专业版 overlay zip 解压覆盖进本树；本包不附带专业版能力文件。
- **`uninstall.sh`**：交互模式逐项确认；`--yes` 只走默认档（不卸 brew 包、不删 `~/.oh-my-zsh`）。按备份还原 `~/.zshrc` 与 starship / Ghostty 配置，删主题、编辑器扩展、终端 Profile 和运行时。
- **`update.sh`**：git 安装下 fetch/pull（本地改动先 stash）并重跑生成器与 `theme.sh`；非 git 安装跳过。无单独的 `--dry-run` / `--plan` 开关。
- **`sync.sh`**：`--export` 打整仓包；`--state-export` / `--state-import` 导出或还原本机钉住状态；`--pull` 按仓库重新部署，但不同的本机 Starship 配置会保留。`--state-import` 会覆盖本机当前状态。
- **`doctor.sh --fix`**：按组逐项询问后执行修复，会改真实环境；不带 `--fix` 时默认只读，`--profile` 也只做静态语法检查。
- **`setup-cli.sh`**：见协议第 7 条；只有 `--config` 指定的文件会被读写。
- **`theme.sh`**：用户给出主题名并执行时直接部署 iTerm2 Profile；`--plan` / `--preview` / `--rollback` 为推荐/辅助路径，不是每次写入的硬前置。

## 免费版有什么

- iTerm2：3 套社区主题、毛玻璃、Triggers、语义 Cmd-click、Shift+Enter
- Ghostty 基础配置模板（非多终端批量同色）
- 安装 / 迁移 / 卸载 / doctor / sync / update / node-mgr / setup-gui / setup-cli
- `./scripts/theme.sh`：iTerm2 换肤 / 画廊 / 预览 / audit / P3
- `./scripts/unlock.sh`：可选叠加专业版 zip

专业版能力缺席时，生成器仍出完整 iTerm2 主题，多终端批量行显示跳过——不报错、不留半成品。

专业版文件不在本树；`scripts/theme.sh` / `scripts/doctor.sh` 里对专业版引擎的引用是存在性检测，缺失时静默跳过。

## 脚本

| 脚本 | 用途 |
|---|---|
| `scripts/doctor.sh` | `--status` / `--parity` / `--profile` / `--fix` |
| `scripts/install.sh` / `scripts/migrate.sh` / `scripts/uninstall.sh` | 装 / 接管 / 卸（推荐先 dry-run） |
| `scripts/theme.sh` | iTerm2 换肤；`--plan` / `--preview` / `--gallery` / `--audit` / `--rollback` / `--p3` |
| `scripts/node-mgr.sh` / `scripts/setup-gui.sh` / `scripts/setup-cli.sh` | Node；GUI；AI CLI diff（`--config <设置文件>` 显式传入） |
| `scripts/sync.sh` / `scripts/update.sh` / `scripts/unlock.sh` | 换机状态导出/导入；更新；可选装专业版 zip |

## 常用命令

```bash
./scripts/install.sh --dry-run && HKW_ASSUME_YES=1 ./scripts/install.sh
./scripts/migrate.sh && ./scripts/migrate.sh --apply
./scripts/theme.sh --plan tokyo-night && ./scripts/theme.sh tokyo-night
./scripts/setup-cli.sh --config <设置文件路径> --check
./scripts/doctor.sh --status
./scripts/uninstall.sh --dry-run
```

## 需要细节时读哪里

| 问题 | 文件 |
|---|---|
| 装完怎么读 `--status`、怎么验收 | [references/first-run.md](references/first-run.md) |
| `~/.zshrc` 每一段做什么 | [references/zshrc-explained.md](references/zshrc-explained.md) |
| iTerm2 图形界面逐项设置 | [references/iterm2-gui-settings.md](references/iterm2-gui-settings.md) |
| 日常技巧 / 快捷键 | [references/tips.md](references/tips.md) / [references/shortcuts.md](references/shortcuts.md) |
| AI CLI 的 diff 配色 | [references/cli-themes.md](references/cli-themes.md) |
| CLI 中英文词条 | [references/i18n.md](references/i18n.md) |

ClawHub 包不重复携带完整手册、README 与 `.zshrc` 详解；这些文档提供在线版本，其余操作参考随包。主仓 `references/` 里的光学校准、场景、色板推导、多终端等文档属于专业版或跨档背景，本包不作为能力承诺。

## 语言与文档层

站点 / README 默认中文。CLI 默认英文；`--lang zh` 可切。Agent 只读本协议；不要把 README 营销段复述成能力承诺。
