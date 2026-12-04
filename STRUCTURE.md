# 目录结构（本仓库特例）

> 组织标准（目录）：`~/.user-agents/standards/huiyonghkw/skills/skill-structure.md`  
> 付费化口径：`~/.user-agents/standards/huiyonghkw/skills/skill-monetize.md`  
> 迁移执行手册：`~/.user-agents/standards/huiyonghkw/skills/skill-monetize-playbook.md`  
> 最终产物与公开交付：`~/.user-agents/standards/huiyonghkw/skills/skill-delivery-quality.md`
> 本文件只写本仓特例与成熟度档位。渠道 × 版本见 [`RELEASE.md`](RELEASE.md)。  
> 公开面策略：**A. Lite 引流**。版本同号靠 `release.sh --check`（根 `VERSION` ↔ Lite SKILL ↔ `edition/VERSION`）。  
> 更新：2026-12-04（统一 hkw CLI；一个产品、两个本地版本与多个交付渠道）

---

## 成熟度

| 档 | 本仓状态 |
|---|---|
| **现况** | **L2+ / 冲 L3**：主仓 = Lite（干净单根历史）；Pro 在 `edition/`；白名单 `--pack`；`RELEASE.md` / `.clawhubignore` / `dist/<channel>/`；日常 **`git push origin`** 推 `main`；Pages = 公开仓 **`docs/`** |
| **对齐前备份** | 脏历史 tip：`backup/pre-t1b-20261119`（已推 `paid` 远程，勿当公开发布源） |

---

## 产品架构与命名

对外只有 **一个产品 Hekouwang Terminal（会勇禾口王·终端工作台）**：macOS 终端主题生成与配置管理工具。核心是一份色板统一多个终端与 CLI 工具链；视觉审计、字体、预览和回滚是质量保障，场景与工作区是增强，AI 是可选放大器。

- **Lite / Pro**：同一产品的两种本地版本，不是两个用户品牌。
- **云端按次生成**：同一产品的云端使用方式，不是第三个用户品牌，也不是 Pro 本地全集。
- **Agent Skill**：可选 AI 入口，普通用户直接使用 `./bin/hkw`，无需 Agent。
- **ClawHub / OpenCoder / SkillPay / SkillHub**：交付渠道，不改变产品归属；技术 slug、包边界和独立版本线继续保留。

| 本地版本 / 使用方式 | 技术 slug | 交付 |
|---|---|---|
| Pro 本地专业版 | `hekouwang-terminal-skill` | overlay zip / SkillPay |
| Lite 本地免费版 | `hekouwang-terminal-lite-skill` | GitHub + Pages + ClawHub + OpenCoder |
| 云端按次生成 | `hekouwang-terminal-generate-paid` | SkillHub Pay Skill（独立版本线；**0.1.3** 已上线） |

本地仓库统一入口是 `bin/hkw`；用户自行放入 `PATH` 后可运行 `hkw`，没有 Homebrew 包或全局自动安装。根 `SKILL.md` = Lite 可选 Agent 协议；`SKILL.lite.md` = Lite 构建母版（`--lite` 时改名为 `SKILL.md`，本仓特例，勿删）；`edition/SKILL.md` + `SKILL.paid-section.md` = Pro 可选 Agent 协议（`--pack` 拼接）。

---

## 目录树

```text
hekouwang-terminal-skill/     # = 公开 Lite 仓本体（origin）
├── SKILL.md                     Lite 入口
├── SKILL.lite.md                Lite 构建母版（导出改名，勿删）
├── bin/hkw                     用户统一 CLI 入口（仓库内 ./bin/hkw）
├── scripts/ · config/ · lib/ · references/
├── tests/
│   ├── test-cli.sh              hkw 命令契约测试
│   └── test-pro-install.sh      Pro 安装、验收与回滚测试
├── docs/                     # GitHub Pages
├── materials/ · listing-skillpay.md
├── RELEASE.md · STRUCTURE.md · .clawhubignore
├── VERSION                   # = edition/VERSION
├── edition/                  # 本地仓：Pro 增量（无公开远程）
├── roadmap/                    # 本地仓：升级与作战地图
├── services/terminal-402/    # 私有按次服务
└── dist/<channel>/              # 不版控；skillpay / clawhub / skillhub / opencoder
```

```text
专业版 overlay zip = edition/（白名单）
免费版 / 公开     = 主仓本身（git push origin）
```

**不再使用 `public/` worktree。**

---

## 归属

主仓 / `edition`+`roadmap` / `services`。货架 `materials/` 可进 git，不进安装包。  
本机 Pro 调试：`./scripts/dev-overlay-from-edition.sh`（叠回路径已 ignore）。

---

## 推送

| Remote | 用途 |
|---|---|
| `origin` | 公开 Lite；**日常 `git push origin`（main）** |
| `paid` | 可选；保留 `backup/pre-t1b-*` 等历史备份，**不要**把干净 main 强推覆盖 paid/main 旧史除非有意归档 |

---

## 导出与打包

| 命令 | 作用 |
|---|---|
| `./scripts/release.sh --lite <目录>` | 导出 Lite 快照（可选；公开面已可直接推主仓） |
| `./scripts/release.sh --pack` | 从 edition 打 Pro overlay → `dist/skillpay/…-paid.zip` |
| `./scripts/pack-skill-zip.sh …` | ClawHub 瘦身包 |
| `python3 scripts/pack-opencoder-zip.py` | OpenCoder 净化 Lite（自 ClawHub zip；不改主仓源码） |
| `./scripts/dev-overlay-from-edition.sh` | 本机叠 Pro |
| `./scripts/release.sh --check` | 自检 |

---

## 最终交付门禁映射

| 验收轴 | 本仓原生路径 |
|---|---|
| 版本与构建 | `release.sh --check`、`release.sh --pack`、`pack-skill-zip.sh` |
| CLI、脚本与安装 | `tests/test-cli.sh`、`tests/test-pro-install.sh`、其余 `tests/test-*.sh`、`./bin/hkw doctor`、真实安装 / 卸载 / 回滚 |
| 公开交付 | `docs/`、公开 `origin/main`、ClawHub latest 与文件清单回读 |
| SkillPay 文案 | `listing-skillpay.md` 与当版 `dist/skillpay/skillpay.md` 逐字一致；版本日志必须保留完整商品描述，上传 ZIP 后从该文件重贴 |

**尚未覆盖**：最终包 Markdown 链接与锚点、双构建 zip 哈希一致、公开外链 HTTP 校验、完整宿主 Agent 行为验收。上述项目前不记 PASS；后续按 `skill-delivery-quality.md` 最小增量补齐，不重写现有构建链。

---

## 待办

- [x] T0 / T1 / T1-b  
- [ ] `examples/`：有素材后再建  

---

## 禁止

- 免费版与专业版同名  
- 给 `edition/`、`roadmap/` 加公开远程  
- 把「必选 `public/`」写回标准  
- `materials/` / listing 进 Skill/ClawHub 包  
- 把 overlay Pro 路径提交进主仓  
- 按次 client 冒充专业版全集  
