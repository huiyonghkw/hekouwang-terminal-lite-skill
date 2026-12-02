---
name: hekouwang-terminal-lite-skill
description: "会勇禾口王·终端工作台（免费版）/ Hekouwang Terminal Lite：安装或迁移 macOS 终端与 .zshrc，iTerm2 社区主题换肤、体检、卸载。用户要配终端配色、提示符、字体，或接管已有 .zshrc 时用。安装会联网：Homebrew / oh-my-zsh / Shell Integration 官方脚本先下载到临时文件并打印 SHA-256，仅 HKW_ASSUME_YES=1 时执行；写操作先 --dry-run / --plan。多终端、光学校准、场景、工作区、色板推导、跟随系统深浅色在专业版 hekouwang-terminal-skill。不用于与终端配色无关的普通编码。"
allowed-tools:
  - Bash
  - Read
  - Edit
  - Glob
  - Grep
metadata:
  version: 3.0.7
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

1. 先 `./scripts/doctor.sh --status`（只读）；已有自定义 `.zshrc` 先 `./scripts/migrate.sh`，禁止直接 `./scripts/install.sh`。全量 doctor 为测启动耗时会多次以交互式 zsh 加载 `~/.zshrc`；`--profile` 用临时 `ZDOTDIR` 做 zprof 取样。
2. 换肤先 `./scripts/theme.sh --plan <name>`；写操作须用户明确要求。
3. 改色板只改源再生成；禁手改生成物。
4. Node 管理器只留一个。
5. **本包是免费版**：不要承诺多终端批量编排、光学校准、场景、工作区、色板推导、跟随系统深浅色；那些能力在专业版里，本包没有对应命令。
6. `install.sh` 默认只下载安装脚本、不执行；用户明确同意联网时才加 `HKW_ASSUME_YES=1`。失败与续跑规则见下节。
7. `setup-cli.sh` 必须带 `--config <路径>`；只改该文件的 `theme` 字段并先备份；`--apply` 才落盘。禁止扫描、猜测任何 CLI 配置目录。
8. **装完要验收**：`./scripts/doctor.sh --status` 的关键行不再显示「未部署 / not deployed」（中文输出是 `—（尚未部署）`）；`./scripts/theme.sh --preview <主题>` 能渲染完整终端。别在只有安装退出码为 0 时就报告完成。

## 写操作与外部影响

装、卸、同步、修复会改动下列位置。用户要执行时，先说明范围再动手。

- **联网**：官方安装脚本先下载到临时文件并打印 SHA-256，仅 `HKW_ASSUME_YES=1` 时执行；Homebrew / oh-my-zsh 失败中止，Shell Integration 未执行时保留文件并继续后续步骤。
- **brew**：装 iTerm2、字体与命令行包，实际装上的记入 `~/.config/hekouwang-terminal/installed-brew.txt`，卸载只按这份清单来。
- **系统与配置**：`defaults` 的 `ApplePressAndHoldEnabled`、iTerm2 偏好、`~/.config/ghostty/config`、`~/.config/starship.toml`、`~/.gitconfig` 的 `include.path`；非本工具生成的文件先备份。Ghostty 的 `ssh-terminfo` 会在首次 SSH 登录时向远端 `~/.terminfo` 写 `xterm-ghostty`。
- **可选**：`HKW_ATUIN_IMPORT=1` 把已有 shell 历史导入 atuin（默认不导入）；检测到 VS Code / Cursor 时安装本工具主题扩展，并替换同名的旧版本目录。
- **`uninstall.sh`**：交互模式逐项确认；`--yes` 只走默认档（不卸 brew 包、不删 `~/.oh-my-zsh`）。按备份还原 `~/.zshrc` 与 starship / Ghostty 配置，删主题、编辑器扩展、终端 Profile 和运行时。
- **`update.sh`**：git 安装下 fetch/pull（本地改动先 stash）并重跑生成器与 `theme.sh`；非 git 安装跳过。
- **`sync.sh`**：`--export` 打整仓包；`--state-export` / `--state-import` 导出或还原本机钉住状态；`--pull` 按仓库重新部署。`--state-import` / `--pull` 会覆盖本机当前状态。
- **`doctor.sh --fix`**：按组逐项询问后执行修复，会改真实环境；不带 `--fix` 时一个字节都不写。
- **`setup-cli.sh`**：见协议第 7 条；只有 `--config` 指定的文件会被读写。

## 免费版有什么

- iTerm2：3 套社区主题、毛玻璃、Triggers、语义 Cmd-click、Shift+Enter
- 安装 / 迁移 / 卸载 / doctor / sync / update / node-mgr / setup-gui / setup-cli
- `./scripts/theme.sh`：iTerm2 换肤 / 画廊 / 预览 / audit / P3
- `./scripts/unlock.sh`：把专业版 zip 解压覆盖进本树

专业版能力缺席时，生成器仍出完整 iTerm2 主题，多终端行显示跳过——不报错、不留半成品。

专业版文件不在本树；`scripts/theme.sh` / `scripts/doctor.sh` 里对专业版引擎的引用是存在性检测，缺失时静默跳过。

## 脚本

| 脚本 | 用途 |
|---|---|
| `scripts/doctor.sh` | `--status` / `--parity` / `--profile` / `--fix` |
| `scripts/install.sh` / `scripts/migrate.sh` / `scripts/uninstall.sh` | 装 / 接管 / 卸（先 dry-run） |
| `scripts/theme.sh` | iTerm2 换肤；`--plan` / `--preview` / `--gallery` / `--audit` / `--rollback` / `--p3` |
| `scripts/node-mgr.sh` / `scripts/setup-gui.sh` / `scripts/setup-cli.sh` | Node；GUI；AI CLI diff（`--config <设置文件>` 显式传入） |
| `scripts/sync.sh` / `scripts/update.sh` / `scripts/unlock.sh` | 换机状态导出/导入；更新；装专业版 zip |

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

安装包只带上面这 7 份。主仓 `references/` 里的光学校准、场景、色板推导、多终端等文档属于专业版或跨档背景，本包不作为能力承诺。

## 语言与文档层

站点 / README 默认中文。CLI 默认英文；`--lang zh` 可切。Agent 只读本协议；不要把 README 营销段复述成能力承诺。
