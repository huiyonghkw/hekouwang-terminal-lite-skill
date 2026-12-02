#!/usr/bin/env python3
"""从 ClawHub Lite zip 生成 OpenCoder 渠道净化包（不改主仓源码）。

依据：~/.user-agents/standards/huiyonghkw/channels/channel-opencoder.md
- 白名单起点 = ClawHub 瘦身包
- 删除站外分发 / 购买 / 升版路由；复杂能力改写成自包含边界
- 确定性 zip → dist/opencoder/<slug>-<ver>-opencoder.zip
"""

from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ARC_HINT = "hekouwang-terminal-lite-skill"  # ClawHub 包根无子目录，文件在 zip 根

BANNED_PHRASES = (
    "ClawHub",
    "clawhub",
    "SkillHub",
    "SkillPay",
    "腾讯 Skill",
    "支付宝",
    "付费版",
    "专业版",
    "付费包",
    "付费订阅",
    "付费主题",
    "付费件",
    "装付费",
    "购买付费",
    "购买只走",
    "购买入口",
    "edition/",
    "listing-skillpay",
    "hekouwang-terminal-skill",
    "hekouwang-terminal-generate-paid",
    "huiyonghkw.github.io",
    "skillpay.alipay.com",
    "skillhub.cn",
    "unlock.sh",
    "¥14.9",
    "¥2.99",
    "¥59",
    "按次",
    "季度订阅",
)

DROP_RELATIVE = {
    "AGENTS.md",
    "scripts/unlock.sh",
    "docs/manual.md",
    "docs/manual.zh-CN.md",
}

TEXT_SUFFIXES = {
    ".md",
    ".txt",
    ".json",
    ".sh",
    ".py",
    ".toml",
    ".yml",
    ".yaml",
    ".zsh",
    ".template",
    ".config",
}


def current_version() -> str:
    return (ROOT / "VERSION").read_text(encoding="utf-8").strip()


def clawhub_zip_path(version: str) -> Path:
    return ROOT / "dist" / "clawhub" / f"hekouwang-terminal-lite-skill-{version}.zip"


def opencoder_zip_path(version: str) -> Path:
    return ROOT / "dist" / "opencoder" / f"hekouwang-terminal-lite-skill-{version}-opencoder.zip"


OPENCODER_SKILL = '''---
name: hekouwang-terminal-lite-skill
description: "会勇禾口王·终端工作台（免费版）/ Hekouwang Terminal Lite：安装或迁移 macOS 终端与 .zshrc，iTerm2 社区主题换肤、体检、卸载。用户要配终端配色、提示符、字体，或接管已有 .zshrc 时用。安装会联网：Homebrew / oh-my-zsh / Shell Integration 官方脚本先下载到临时文件并打印 SHA-256，仅 HKW_ASSUME_YES=1 时执行；写操作先 --dry-run / --plan。本包仅含 iTerm2 社区主题与基础脚本；多终端批量编排、光学校准、场景、工作区、色板推导、跟随系统深浅色不在本包，无法可靠处理时说明限制。不用于与终端配色无关的普通编码。"
allowed-tools:
  - Bash
  - Read
  - Edit
  - Glob
  - Grep
metadata:
  version: {version}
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

> **定位**：Agent 操作协议。人类看 [`README.md`](README.md)。
> **英文名**：Hekouwang Terminal Lite · Skill 名：`hekouwang-terminal-lite-skill`

`<skill>` = 本文件所在目录。

## Agent 协议

1. 先 `./scripts/doctor.sh --status`（只读）；已有自定义 `.zshrc` 先 `./scripts/migrate.sh`，禁止直接 `./scripts/install.sh`。全量 doctor 为测启动耗时会多次以交互式 zsh 加载 `~/.zshrc`；`--profile` 用临时 `ZDOTDIR` 做 zprof 取样。
2. 换肤先 `./scripts/theme.sh --plan <name>`；写操作须用户明确要求。
3. 改色板只改源再生成；禁手改生成物。
4. Node 管理器只留一个。
5. **本包边界**：不要承诺多终端批量编排、光学校准、场景、工作区、色板推导、跟随系统深浅色；本包没有对应命令。用户需要这些能力时，说明本包限制，不硬凑结论。
6. `install.sh` 默认只下载安装脚本、不执行；用户明确同意联网时才加 `HKW_ASSUME_YES=1`。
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

## 本包有什么

- iTerm2：3 套社区主题、毛玻璃、Triggers、语义 Cmd-click、Shift+Enter
- 安装 / 迁移 / 卸载 / doctor / sync / update / node-mgr / setup-gui / setup-cli
- `./scripts/theme.sh`：iTerm2 换肤 / 画廊 / 预览 / audit / P3

可选扩展模块缺席时，生成器仍出完整 iTerm2 主题，多终端行显示跳过——不报错、不留半成品。

## 脚本

| 脚本 | 用途 |
|---|---|
| `scripts/doctor.sh` | `--status` / `--parity` / `--profile` / `--fix` |
| `scripts/install.sh` / `scripts/migrate.sh` / `scripts/uninstall.sh` | 装 / 接管 / 卸（先 dry-run） |
| `scripts/theme.sh` | iTerm2 换肤；`--plan` / `--preview` / `--gallery` / `--audit` / `--rollback` / `--p3` |
| `scripts/node-mgr.sh` / `scripts/setup-gui.sh` / `scripts/setup-cli.sh` | Node；GUI；AI CLI diff（`--config <设置文件>` 显式传入） |
| `scripts/sync.sh` / `scripts/update.sh` | 换机状态导出/导入；更新 |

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

安装包只带上面这 7 份参考。超出本包能力的请求，说明限制，不硬凑结论。

## 语言与文档层

README 默认中文。CLI 默认英文；`--lang zh` 可切。Agent 只读本协议；不要把 README 营销段复述成能力承诺。
'''

OPENCODER_README = '''# 会勇禾口王 · 终端工作台（免费版）

macOS 终端观感与效率 Skill：安装或迁移 `.zshrc`，用 3 套社区主题给 iTerm2 换肤，并提供体检、卸载与换机同步。许可 MIT。

## 安装

在 OpenCoder 扩展中心安装本技能。运行需要 macOS 上的 `bash` / `zsh` / `python3`；首次完整安装会按需联网获取 Homebrew、oh-my-zsh 与 iTerm2 Shell Integration（脚本先下载到临时文件并打印 SHA-256，仅明确同意后执行）。

## 快速开始

把 `<skill>` 换成本技能安装目录：

```bash
cd <skill>
./scripts/doctor.sh --status
./scripts/install.sh --dry-run
./scripts/theme.sh --plan tokyo-night
./scripts/theme.sh --preview tokyo-night
```

已有自定义 `.zshrc` 时先跑 `./scripts/migrate.sh`，不要直接覆盖安装。

## 本包能力

- iTerm2 社区主题换肤（预览 / 计划 / 回滚）
- 安装、迁移、卸载、doctor、sync、update
- Node 管理器切换、GUI 辅助、AI CLI 主题 diff（须显式 `--config`）

## 边界

本包**不含**多终端批量编排、光学校准、场景、工作区、色板推导与跟随系统深浅色。用户提出这些需求时，说明本包限制，不硬凑结论、不引导到其他商店。

## 许可与变更

- [`LICENSE.txt`](LICENSE.txt)：MIT
- [`CHANGELOG.md`](CHANGELOG.md)
'''

OPENCODER_README_EN = '''# Hekouwang Terminal Lite

macOS terminal look-and-feel skill: install or migrate `.zshrc`, switch among 3 community iTerm2 themes, plus doctor, uninstall, and machine sync. MIT license.

## Install

Install from the OpenCoder extension center. Needs `bash`, `zsh`, and `python3` on macOS. Full install may download Homebrew / oh-my-zsh / iTerm2 Shell Integration into temp files (SHA-256 printed); run only with explicit consent (`HKW_ASSUME_YES=1`).

## Quick start

```bash
cd <skill>
./scripts/doctor.sh --status
./scripts/install.sh --dry-run
./scripts/theme.sh --plan tokyo-night
```

If you already customize `.zshrc`, run `./scripts/migrate.sh` first.

## Scope

Included: iTerm2 community themes, install/migrate/uninstall/doctor/sync/update, node manager, GUI helpers, AI CLI theme diff with explicit `--config`.

Not included: multi-terminal batch theming, optical calibration, scenes, workspaces, palette derivation, follow-system appearance. When those are requested, state the limit; do not invent results or send users elsewhere.

## License

See [`LICENSE.txt`](LICENSE.txt) (MIT) and [`CHANGELOG.md`](CHANGELOG.md).
'''

OPENCODER_MANUAL = '''# 使用说明（本包）

本说明只覆盖当前安装包里的能力。

## 安装与迁移

1. `./scripts/doctor.sh --status` 看现状。
2. 已有自定义 `.zshrc` → `./scripts/migrate.sh`，确认后再 `--apply`。
3. 新机器 → `./scripts/install.sh --dry-run`，同意联网后加 `HKW_ASSUME_YES=1` 再执行。

## 换肤

```bash
./scripts/theme.sh          # 列表
./scripts/theme.sh --plan tokyo-night
./scripts/theme.sh tokyo-night
./scripts/theme.sh --preview tokyo-night
./scripts/theme.sh --rollback
```

## 体检与卸载

```bash
./scripts/doctor.sh --status
./scripts/uninstall.sh --dry-run
```

## 边界

超出 iTerm2 社区主题与上述脚本的能力（多终端批量、光学、场景、工作区、色板推导、跟随系统）不在本包。无法可靠处理时说明限制即可。
'''

OPENCODER_LINKS = '''#!/usr/bin/env bash
# 对外链接（OpenCoder 渠道包：自包含，无站外商店深链）
# shellcheck shell=bash

HKW_URL_HOME=""
HKW_URL_DOCS=""
HKW_URL_BUY=""
HKW_URL_SKILLPAY=""
HKW_URL_SKILLHUB=""
'''


def ensure_clawhub(version: str) -> Path:
    path = clawhub_zip_path(version)
    if path.is_file():
        return path
    out = str(path)
    print(f"缺少 ClawHub 包，先构建：{out}", flush=True)
    subprocess.check_call([str(ROOT / "scripts" / "pack-skill-zip.sh"), out], cwd=ROOT)
    if not path.is_file():
        raise FileNotFoundError(path)
    return path


def extract_clawhub(zip_path: Path, dest: Path) -> None:
    with zipfile.ZipFile(zip_path) as zf:
        zf.extractall(dest)


def write_text(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text if text.endswith("\n") else text + "\n", encoding="utf-8")


def scrub_text(rel: str, text: str) -> str:
    # 脚本头与帮助里的历史产品名 → Lite slug（避免 Pro slug 残留）
    text = text.replace("hekouwang-terminal-skill", "hekouwang-terminal-lite-skill")
    text = text.replace("hekouwang-terminal-generate-paid", "hekouwang-terminal-lite-skill")

    replacements = [
        ("付费包", "扩展模块"),
        ("付费版", "扩展能力"),
        ("专业版", "扩展能力"),
        ("付费件", "扩展文件"),
        ("付费主题", "扩展主题"),
        ("把付费包解压进本目录即自动全出。", "安装扩展模块后即可生成更多目标。"),
        ("以下属付费包，当前不生成：", "以下可选模块未安装，当前不生成："),
        ("属付费包，开源版不含", "本包不含"),
        ("从你的付费包里再拷一份 brand.py 回来", "扩展色板缺失，请从完整安装源恢复 brand.py"),
        ("ClawHub", "本扩展"),
        ("clawhub", "extension"),
        ("SkillHub", "远端服务"),
        ("SkillPay", "商店"),
        ("支付宝", "支付渠道"),
        ("腾讯 Skill", "远端 Skill"),
        ("huiyonghkw.github.io/hekouwang-terminal-lite-skill", "localhost"),
        ("https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/", ""),
        ("https://skillhub.cn/skills/indiv-huiyonghkw/hekouwang-terminal-generate-paid", ""),
        ("https://skillpay.alipay.com/shelf/product?productId=P0806000213867166&merchantCode=huiyonghkw", ""),
        ("skillpay.alipay.com", ""),
        ("skillhub.cn", ""),
        ("listing-skillpay.md", "listing.md"),
        ("edition/", "overlay/"),
        ("unlock.sh", "sync.sh"),
        ("¥14.9", ""),
        ("¥2.99", ""),
        ("¥59.6", ""),
        ("¥59.9", ""),
        ("按次", "按需"),
        ("季度订阅", "订阅"),
        ("购买入口", "入口"),
        ("购买只走平台", "仅通过官方安装渠道获取"),
        ("购买付费", "获取扩展"),
        ("装付费", "装扩展"),
        ("付费订阅", "订阅"),
    ]
    for old, new in replacements:
        text = text.replace(old, new)

    # 手册式对比表残留的空购买句清理
    text = re.sub(r"（定价与平台购买入口）", "（本包自包含）", text)
    text = re.sub(r"想要扩展能力\s*→[^\n]*\n?", "需要扩展能力时，说明本包限制，不硬凑结论。\n", text)
    return text


def sanitize_tree(stage: Path, version: str) -> list[str]:
    for rel in sorted(DROP_RELATIVE):
        path = stage / rel
        if path.exists():
            path.unlink()

    write_text(stage / "SKILL.md", OPENCODER_SKILL.format(version=version))
    write_text(stage / "README.md", OPENCODER_README)
    write_text(stage / "README.en.md", OPENCODER_README_EN)
    write_text(
        stage / "CHANGELOG.md",
        (
            f"# 版本记录\n\n## v{version}\n\n"
            "- OpenCoder 渠道净化包：仅保留本包可运行的 Lite 能力。\n"
            "- 清除站外分发与购买引导；超出能力时说明限制。\n"
        ),
    )
    write_text(stage / "docs" / "manual.zh-CN.md", OPENCODER_MANUAL)
    write_text(stage / "docs" / "manual.md", OPENCODER_MANUAL)
    write_text(stage / "lib" / "links.sh", OPENCODER_LINKS)

    meta_path = stage / "_meta.json"
    meta = json.loads(meta_path.read_text(encoding="utf-8"))
    meta["version"] = version
    meta["displayName"] = "会勇禾口王 · 终端工作台（免费版）"
    meta["description"] = (
        "macOS 终端工作台（免费版）：3 套社区主题的 iTerm2（毛玻璃、Triggers、语义 Cmd-click、Shift+Enter），"
        "加安装、迁移、换肤、体检、卸载脚本。安装可联网下载官方脚本（先落临时文件并打印 SHA-256）。"
        "多终端批量、光学、场景、工作区、色板推导不在本包。"
    )
    scripts = [s for s in meta.get("scripts", []) if s != "scripts/unlock.sh"]
    meta["scripts"] = scripts
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    kept: list[str] = []
    for path in sorted(stage.rglob("*")):
        if not path.is_file():
            continue
        if "__pycache__" in path.parts or path.suffix in {".pyc", ".pyo"}:
            path.unlink()
            continue
        rel = path.relative_to(stage).as_posix()
        if path.suffix.lower() in TEXT_SUFFIXES or path.name in {"VERSION", "LICENSE.txt"}:
            if rel in {
                "SKILL.md",
                "README.md",
                "README.en.md",
                "CHANGELOG.md",
                "docs/manual.md",
                "docs/manual.zh-CN.md",
                "lib/links.sh",
                "_meta.json",
            }:
                kept.append(rel)
                continue
            raw = path.read_bytes()
            try:
                text = raw.decode("utf-8")
            except UnicodeDecodeError:
                kept.append(rel)
                continue
            path.write_text(scrub_text(rel, text), encoding="utf-8")
        kept.append(rel)
    return sorted(set(kept))


def scan_banned(stage: Path) -> None:
    hits = []
    for path in stage.rglob("*"):
        if not path.is_file():
            continue
        if path.suffix.lower() not in TEXT_SUFFIXES and path.name not in {"VERSION", "LICENSE.txt"}:
            continue
        text = path.read_text(encoding="utf-8")
        for phrase in BANNED_PHRASES:
            if phrase in text:
                hits.append(f"{path.relative_to(stage).as_posix()}: {phrase}")
    if hits:
        preview = "\n".join(hits[:40])
        more = "" if len(hits) <= 40 else f"\n…共 {len(hits)} 处"
        raise ValueError(f"OpenCoder 禁用引导残留：\n{preview}{more}")


def write_zip(stage: Path, out: Path, files: list[str]) -> None:
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(prefix=out.name + ".", suffix=".tmp", dir=out.parent, delete=False) as fh:
        tmp = Path(fh.name)
    try:
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zf:
            for rel in files:
                info = zipfile.ZipInfo(rel, (1980, 1, 1, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                info.external_attr = 0o100644 << 16
                info.flag_bits |= 0x800
                info.create_system = 3
                zf.writestr(info, (stage / rel).read_bytes())
        os.replace(tmp, out)
    finally:
        if tmp.exists():
            tmp.unlink()


def verify_zip(path: Path, version: str) -> int:
    with zipfile.ZipFile(path) as zf:
        if zf.testzip() is not None:
            raise ValueError("zip CRC 校验失败")
        names = set(zf.namelist())
        for required in ("SKILL.md", "README.md", "_meta.json", "VERSION", "scripts/theme.sh"):
            if required not in names:
                raise ValueError(f"缺文件：{required}")
        for banned in ("AGENTS.md", "scripts/unlock.sh"):
            if banned in names:
                raise ValueError(f"不应包含：{banned}")
        meta = json.loads(zf.read("_meta.json").decode("utf-8"))
        if str(meta.get("version")) != version:
            raise ValueError("包内版本不一致")
        if "scripts/unlock.sh" in meta.get("scripts", []):
            raise ValueError("_meta.json 仍列出 unlock.sh")
        for name in sorted(names):
            lower = name.lower()
            if not lower.endswith(tuple(TEXT_SUFFIXES) + ("version", "license.txt")):
                if not any(lower.endswith(s) for s in TEXT_SUFFIXES) and Path(name).name not in {
                    "VERSION",
                    "LICENSE.txt",
                }:
                    continue
            raw = zf.read(name)
            try:
                text = raw.decode("utf-8")
            except UnicodeDecodeError:
                continue
            for phrase in BANNED_PHRASES:
                if phrase in text:
                    raise ValueError(f"OpenCoder 禁用引导残留：{name}: {phrase}")
        return len(names)


def run_package_selftest(zip_path: Path) -> dict:
    """从最终 ZIP 解压，跑只读主路径（不写真实 HOME 配置）。"""
    results = {"checks": []}
    with tempfile.TemporaryDirectory(prefix="opencoder-run-") as tmp:
        dest = Path(tmp) / "pkg"
        dest.mkdir()
        with zipfile.ZipFile(zip_path) as zf:
            zf.extractall(dest)
        # bash -n
        sh_files = sorted(dest.glob("scripts/*.sh"))
        for sh in sh_files:
            proc = subprocess.run(["bash", "-n", str(sh)], capture_output=True, text=True)
            results["checks"].append(
                {
                    "name": f"bash -n {sh.name}",
                    "exit_code": proc.returncode,
                    "ok": proc.returncode == 0,
                    "stderr": (proc.stderr or "")[:400],
                }
            )
            if proc.returncode != 0:
                raise RuntimeError(f"bash -n 失败：{sh.name}: {proc.stderr}")
        # theme list / plan dry
        env = {**os.environ, "HKW_LANG": "en"}
        list_proc = subprocess.run(
            ["bash", "scripts/theme.sh"],
            cwd=dest,
            capture_output=True,
            text=True,
            env=env,
        )
        results["checks"].append(
            {
                "name": "theme.sh list",
                "exit_code": list_proc.returncode,
                "ok": list_proc.returncode == 0 and "tokyo-night" in (list_proc.stdout + list_proc.stderr),
                "stdout_tail": (list_proc.stdout or list_proc.stderr)[-500:],
            }
        )
        if list_proc.returncode != 0:
            raise RuntimeError(f"theme.sh list 失败：{list_proc.stderr}")
        plan_proc = subprocess.run(
            ["bash", "scripts/theme.sh", "--plan", "tokyo-night"],
            cwd=dest,
            capture_output=True,
            text=True,
            env=env,
        )
        results["checks"].append(
            {
                "name": "theme.sh --plan tokyo-night",
                "exit_code": plan_proc.returncode,
                "ok": plan_proc.returncode == 0,
                "stdout_tail": (plan_proc.stdout or plan_proc.stderr)[-800:],
            }
        )
        if plan_proc.returncode != 0:
            raise RuntimeError(f"theme.sh --plan 失败：{plan_proc.stderr}")
        gen = subprocess.run(
            ["python3", "_generate.py"],
            cwd=dest / "config" / "themes",
            capture_output=True,
            text=True,
        )
        results["checks"].append(
            {
                "name": "config/themes/_generate.py",
                "exit_code": gen.returncode,
                "ok": gen.returncode == 0,
                "stdout_tail": (gen.stdout or gen.stderr)[-500:],
            }
        )
        if gen.returncode != 0:
            raise RuntimeError(f"_generate.py 失败：{gen.stderr}")
    results["ok"] = all(c.get("ok") for c in results["checks"])
    return results


def build(out: Path, force: bool = False) -> tuple[Path, str, int]:
    version = current_version()
    if out.exists() and not force:
        raise FileExistsError(f"输出已存在：{out}；确认未发布且确需覆盖时加 --force")
    src = ensure_clawhub(version)
    with tempfile.TemporaryDirectory(prefix="hkw-opencoder-") as tmp:
        stage = Path(tmp) / "stage"
        stage.mkdir()
        extract_clawhub(src, stage)
        files = sanitize_tree(stage, version)
        scan_banned(stage)
        write_zip(stage, out, files)
    count = verify_zip(out, version)
    return out, version, count


def selftest() -> int:
    version = current_version()
    dist = ROOT / "dist"
    dist.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="opencoder-selftest-", dir=dist) as tmp:
        out = Path(tmp) / "opencoder.zip"
        build(out, force=True)
        count = verify_zip(out, version)
        second = Path(tmp) / "second.zip"
        build(second, force=True)
        if out.read_bytes() != second.read_bytes():
            raise AssertionError("确定性构建失败：两次内容不一致")
        race = Path(tmp) / "race.zip"

        def _once(_):
            build(race, force=True)

        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            list(pool.map(_once, range(2)))
        verify_zip(race, version)
        assert not list(Path(tmp).glob("*.tmp"))
        run_package_selftest(out)
    print(f"selftest: 全部通过（{count} 文件、禁用词清零、确定性构建、主路径实测）")
    return 0


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description="构建 OpenCoder Lite 净化安装包")
    parser.add_argument("--out", help="输出 zip")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--selftest", action="store_true")
    parser.add_argument("--run-selftest-on-out", action="store_true", help="对输出包再跑主路径实测")
    args = parser.parse_args(argv)
    if args.selftest:
        try:
            return selftest()
        except Exception as exc:  # noqa: BLE001 — CLI 边界
            print(f"selftest 失败：{exc}", file=sys.stderr)
            return 1

    version = current_version()
    out = Path(args.out) if args.out else opencoder_zip_path(version)
    if not out.is_absolute():
        out = (Path.cwd() / out).resolve()
    try:
        path, version, count = build(out, force=args.force)
    except FileExistsError as exc:
        print(str(exc), file=sys.stderr)
        return 2
    except Exception as exc:  # noqa: BLE001
        print(f"构建失败：{exc}", file=sys.stderr)
        return 1

    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    print(f"打包完成：{path}")
    print(f"包内 {count} 个文件，版本 {version}；站外分发与购买引导检查通过")
    print(f"SHA256：{digest}")
    if args.run_selftest_on_out:
        results = run_package_selftest(path)
        print(f"主路径实测：{'通过' if results['ok'] else '失败'}（{len(results['checks'])} 项）")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
