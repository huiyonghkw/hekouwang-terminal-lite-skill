# AGENTS.md

本文件面向首次接触本仓库的 AI 编码代理。先读本文，再按任务查阅 `README.md`、`docs/manual.zh-CN.md`、`SKILL.md`、`STRUCTURE.md` 和 `RELEASE.md`。`STRUCTURE.md` 与 `RELEASE.md` 记录当前仓库边界、渠道和发布口径；旧脚本注释若仍描述“母版 / 子仓”流程，以这两份文档和实际代码为准。

## 1. 项目概览

“会勇禾口王·终端工作台”（Hekouwang Terminal）是仅面向 macOS 的终端主题生成与配置管理工具，不是常规 Web 应用或 Python 包。核心是一份色板统一多个终端与 CLI 工具链；视觉审计、字体、预览与回滚是质量保障，场景与工作区是增强，AI 是可选放大器。普通用户直接使用 `./bin/hkw`，无需 Agent。

对外是**一个产品、两个本地版本、多个交付渠道与一种云端使用方式**；技术 slug、包边界和独立版本线不能混称或混发：

- **Lite / 免费本地版**：主仓本身，slug 为 `hekouwang-terminal-lite-skill`，MIT。提供 3 套社区主题及 iTerm2 配置。根 `SKILL.md` 是当前 Lite 可选 Agent 协议，`SKILL.lite.md` 是 Lite 导出母版，两者都不能删。
- **Pro / 专业本地版**：`edition/` 中的增量文件，slug 为 `hekouwang-terminal-skill`，专有许可。通过 overlay zip 叠加到 Lite，增加品牌主题、多终端与工具链生成、字体光学校准、场景、工作区等能力。
- **云端按次生成**：`services/terminal-402/`，slug 为 `hekouwang-terminal-generate-paid`，独立版本线。它是同一产品的云端使用方式及 SkillHub Pay Skill 客户端与 402 计量服务，不是第三个用户品牌，也不是 Pro 本地全集。

Agent Skill 只是可选 AI 入口。ClawHub / OpenCoder / SkillPay / SkillHub 是交付渠道，不得把渠道名当成独立产品品牌。

## 2. 技术栈与关键配置

主仓没有根级 `pyproject.toml`、`package.json`、锁文件、Makefile 或 CI workflow，也没有统一的 `npm install` / `pip install` 构建步骤。不要自行套用 npm、pytest 或 Python 包构建流程。

主要技术栈：

- macOS Bash（须兼容系统自带 Bash 3.2）、Zsh、Python 3 标准库；安装流程还使用 Homebrew、curl 和 git。
- JSON / plist / YAML / shell / TOML 配置产物。
- `docs/` 下无需构建即可部署的静态 HTML、CSS、JavaScript；Tailwind 配置和生成后的本地资源已入库。
- 按次服务使用 Python 标准库 HTTP 服务器与 SQLite；真实支付宝适配器的依赖单列在 `services/terminal-402/requirements.txt`。
- 按次客户端使用 Node.js `.mjs` 和内置 `node:test`，没有 `package.json` 或第三方 npm 依赖。

关键配置及其作用：

| 文件 | 作用与边界 |
|---|---|
| `VERSION` | Lite / Pro 本地产品版本真源；按次客户端不共用此版本线 |
| `SKILL.md`、`SKILL.lite.md` | Lite Agent 协议与导出母版，含 Skill frontmatter 和版本号 |
| `config/themes/palettes/community.py` | Lite 社区色板真源 |
| `config/zshrc.template*`、`config/ghostty.config`、`config/starship.toml`、`config/keymap.json`、`config/node/` | 安装时部署的 shell、终端、提示符、键位与 Node 管理器模板 |
| `tailwind.config.js` | 官网 Tailwind 扫描范围和样式扩展；不代表存在根级 npm 构建 |
| `config/themes/ecosystem/vscode/package.json` | VS Code / Cursor 主题扩展清单，属于 Pro / 本地 overlay 内容，不是根项目构建清单 |
| `services/terminal-402/requirements.txt` | 真实支付宝服务端依赖；MOCK 测试不需要安装这些依赖 |
| `services/terminal-402/.env.example` | 服务环境变量示例；真实 `.env` 和密钥不得入库 |
| `services/terminal-402/Dockerfile`、`docker-compose.example.yml` | 服务端容器与持久卷部署脚手架 |

## 3. 仓库边界与模块划分

| 路径 | 职责 |
|---|---|
| `bin/hkw` | 用户统一 CLI 入口；仓库内用 `./bin/hkw`，用户自行放入 `PATH` 后可用 `hkw`。没有 Homebrew 包或全局自动安装 |
| `scripts/` | CLI 底层实现、契约外高级工具与维护者入口：安装、迁移、换肤、体检、同步、更新、卸载、站点生成与打包；`setup-cli.sh` 不属于 `hkw` 契约 |
| `lib/` | 共享 shell / Python 基础层：事务快照与回滚、备份、主题别名、部署一致性检查、链接和中英文词条 |
| `config/themes/palettes/` | 色板真源。Lite 跟踪 `community.py`；品牌色板和推导器属于 `edition/` |
| `config/themes/_generate.py` | 核心生成器；从色板生成 iTerm2 Dynamic Profile，Pro 模块存在时再生成多终端和工具链产物 |
| `config/themes/_audit.py`、`palettes/_audit.py` | 对生成结果做对比度、选区、语义表面、色盲分离、语法色等视觉门禁 |
| `config/themes/_preview.py` | 终端预览、画廊及金标快照回归 |
| `config/themes/*.json`、`ghostty/`、`warp/`、`ecosystem/` | 生成产物，不要手工改色；后三类主要是 Pro / 本地 overlay 内容 |
| `references/` | 使用手册和专项参考；多份文档有中英文镜像 |
| `docs/` | GitHub Pages 静态站点和完整手册；部分 HTML / XML / CSS 区块由脚本生成 |
| `tests/` | 主仓 Bash 回归测试与本地 Pro 金标 |
| `edition/` | 独立本地 git 仓，保存 Pro overlay 真源、Pro Skill 与金标；父仓忽略它，不得添加公开 remote |
| `services/terminal-402/` | 独立私有 git 仓，保存按次服务、客户端、测试与部署脚手架；父仓忽略它 |
| `roadmap/` | 独立本地规划仓，不是产品运行时代码 |
| `materials/`、`listing-skillpay.md` | 货架素材与商品文案，可留在主仓，但不得进入 Skill / ClawHub / Pro 安装包 |
| `dist/` | 各渠道构建产物，父仓不跟踪；Pro 用 `dist/skillpay/`，Lite 用 `dist/clawhub/` |

`scripts/dev-overlay-from-edition.sh` 会把 `edition/` 叠回主仓工作区供本机 Pro 调试，并写 `.hkw-edition-overlay` 标记。叠入的 Pro 路径由 `.gitignore` 排除；看到这些文件不代表它们是 Lite 源码。**修改 Pro 真源应改 `edition/`，不要把叠回副本提交到主仓。** 纯 Lite 导出不依赖这些本地文件，缺 Pro 模块时生成器应只生成 iTerm2 并正常降级。

版本真源是根 `VERSION`。升本地产品版本时同步根 `VERSION`、`SKILL.md`、`SKILL.lite.md`、`edition/VERSION` 和 `edition/SKILL.md`；按次客户端版本独立维护。

## 4. 运行与生成架构

### 用户 CLI 契约

本地仓库入口是 `./bin/hkw`；安装后只有用户自行把 `bin/hkw` 放入 `PATH`，才能直接使用 `hkw`。不得声称已有 Homebrew 或全局自动安装。公开命令为：

- `./bin/hkw --version`
- `./bin/hkw capabilities [--json]`
- `./bin/hkw doctor [--json]`，并保留原 doctor 参数
- `./bin/hkw theme list|preview|plan|apply|rollback`
- `./bin/hkw scene|font|workspace|palette|import|sync|install|migrate|update|uninstall`
- `./bin/hkw theme auto ...`（Pro 跟随系统）与 `./bin/hkw pro install <zip>` / `./bin/hkw pro rollback`

`setup-cli` 不在 CLI 契约中，仍用 `scripts/setup-cli.sh`。面向普通用户的安装、换肤、维护和 Pro 购买文档应优先写 `hkw`；底层脚本只用于维护、实现或契约外高级能力，不再把 Agent Skill 写成使用前提。

### 主产品

数据流如下：

1. `config/themes/palettes/__init__.py` 自动加载同目录色板模块，合并非品牌色板并按视觉约束归一化。
2. `(cd config/themes && python3 _generate.py)` 生成各主题 iTerm2 JSON 和显示名边表 `names.json`。
3. `generators.load_pro()` 尝试加载可选 `generators/pro.py`；不存在时返回 `None`，Lite 继续运行，不留下多终端半成品。
4. `scripts/theme.sh` 将选中的 Profile 部署为 iTerm2 的 `hekouwang-active-theme.json`。Pro 存在时还把工具链配置部署到 `~/.config/hekouwang-terminal/current/`。
5. 安装后的 Zsh 模板固定读取 `current/`，所以换肤不需要重写 `.zshrc`。starship 使用 ANSI 色名，故意不生成固定 hex 主题。
6. 换肤写操作经 `lib/transaction.sh` 和 `lib/transaction.py` 做白名单快照；事务快照全部保留、不自动删除，可 `--plan` 预演、`--rollback` 回滚。白名单是安全边界，不能为了通用备份而任意扩大。

主要运行状态在 `~/.config/hekouwang-terminal/`；备份在 `~/.hekouwang-terminal-backups/`。个人 alias / PATH 应放 `~/.zshrc.local`，不要放进会被模板覆盖的段落。

### 按次服务

请求链为：`app.py`（HTTP）→ `service.py`（402、验付、交付、幂等）→ `billing.py`（MOCK / 支付宝适配器）与 `handlers.py`（主题 / 光学结果）→ `store.py`（SQLite 订单和履约记录）。`config.py` 从环境变量加载配置，`assets/` 只含烘焙后的交付片段，不交付 palettes 源码。

HTTP 入口为 `POST /v1/generate`，另有 `GET /healthz` 和 `GET /readyz`。未付费返回 402 与 `Payment-Needed`；带 `Payment-Proof` 重试后验付、生成并确认履约；同一订单和凭证可幂等回放。TLS 由反向代理终止，容器内服务监听 HTTP。

客户端 `client/scripts/generate-paid.mjs` 负责调用、付款编排和重试，不签名、不存密钥。相同请求重试复用 `request_id`，请求内容变化必须换新 ID。

## 5. 常用开发、生成与运行命令

### 主产品

```bash
# 改色板后重新生成；会重写生成产物并清理严格匹配的孤儿产物
(cd config/themes && python3 _generate.py)

# 只读视觉门禁
python3 config/themes/_audit.py --gate
./scripts/theme.sh --audit

# 安全的本机状态检查
./bin/hkw doctor --status
./bin/hkw doctor --parity

# 安装 / 换肤 / 卸载先预演；实际写命令仅在用户明确要求时执行
./bin/hkw install --dry-run
./bin/hkw theme plan tokyo-night
./bin/hkw uninstall --dry-run

# 已有自定义 .zshrc 时先出迁移报告
./bin/hkw migrate

# 发布前综合静态检查
./scripts/release.sh --check
```

默认 `hkw doctor` 不执行 shell 启动配置；`--profile` 也只做 `zsh -n` 静态语法检查。只读巡检优先用 `--status`。`hkw doctor --fix` 会执行修复，不属于只读命令。`hkw update` 会 fetch / pull、stash 本地改动并重新部署主题；只读更新检查用 `hkw update --check`。

### 静态站点

站点直接由 `docs/` 发布，无 npm 构建步骤，也不要引入外部 CDN。相关真源变化后运行对应生成器：

```bash
python3 scripts/gen-site-themes.py
python3 scripts/gen-site-themes.py css
python3 scripts/gen-site-changelog.py
python3 scripts/gen-site-meta.py

# 只读一致性检查
python3 scripts/gen-site-themes.py --check
python3 scripts/gen-site-changelog.py --check
python3 scripts/gen-site-meta.py --check
```

主题卡与 `t-live.css` 来自主题 JSON / `names.json`；更新日志、feed、badge 和 sitemap 来自 `CHANGELOG-OSS.md`、`VERSION` 与 `docs/` 文件树。只改生成器标记之间的内容时，应改对应真源再生成，不要手改派生副本。

### 按次服务

```bash
cd services/terminal-402
mkdir -p data

# MOCK 本地运行；不需要真实支付宝密钥
MOCK_BILLING=1 \
ORDER_DB_PATH=./data/orders.db \
TERMINAL_402_ASSETS_DIR=./assets \
python3 app.py

# 服务默认监听 127.0.0.1:8080；另开终端检查
curl -sS http://127.0.0.1:8080/healthz
curl -sS http://127.0.0.1:8080/readyz
```

真实计费环境需要按 `requirements.txt` 安装依赖并配置 `.env.example` 所列变量。不要把真实 `.env`、私钥或订单数据库复制进仓库或镜像。

## 6. 测试策略

项目没有 pytest、npm test 或 CI 总入口；按实际改动运行下列测试，不能用 `release.sh --check` 替代功能测试。

```bash
# 主仓全部现有 Bash 测试
for t in tests/test-*.sh; do "$t" || exit; done

# 也可逐项定位
tests/test-cli.sh          # bin/hkw 命令分派、帮助、JSON 与 Pro CLI 契约
tests/test-pro-install.sh  # Pro 安装、自动验收、失败回滚与显式回滚
tests/test-visual.sh       # 视觉门禁正 / 反例 + 预览金标
tests/test-p3.sh           # P3 开启及完整退回 sRGB
tests/test-parity.sh       # 源色板与部署结果一致 / 漂移
tests/test-transaction.sh  # 文件与目录快照回滚

# 按次服务端契约
(cd services/terminal-402 && python3 -m unittest discover -s tests -v)

# 按次 Node 客户端 MOCK 链路
(cd services/terminal-402 && node --test client/test/generate-paid.test.mjs)
```

测试约定：

- Bash 测试用 `mktemp` 和 `trap` 清理临时目录；`test-p3.sh` 还用假 `defaults` / `tmux` 防止修改真实终端。新增测试必须延续这种隔离，不得拿开发者真实 `$HOME` 做写测试。
- `test-visual.sh` 同时验证正常色板和多种故意损坏的反例。`tests/golden/` 不存在时只跳过金标段，不跳过其他视觉门禁。
- 只有确认预览变化是预期行为时才运行 `python3 config/themes/_preview.py --snapshot tests/golden` 重拍金标；不要用重拍掩盖回归。
- 服务端测试使用临时 SQLite 数据库和真实本地 HTTP 端口的 MOCK，不访问真实支付网关。
- 客户端测试默认会写 `client/.state/`（0600 状态文件，已忽略）。需要完全隔离时在临时副本中运行同一测试，不要提交支付凭证、pending 状态或回执。
- 当前没有自动 CI；本机通过后仍需审查 `git diff`，打包后还要检查 zip 实际文件清单。

## 7. 代码与文档约定

- **Bash 3.2 兼容**：不用关联数组等 Bash 4+ 特性。空数组在 `set -u` 下按现有 `${x+"${x[@]}"}` 风格守护；变量后紧接全角字符时写成 `${VAR}`，避免被并入变量名。
- 保留各脚本已有的 `set -e` / `set -u` 风格和显式退出码处理。特别是在没有 `set -e` 的脚本里，不能用管道或后续成功命令吞掉门禁失败。
- 外部输出走 `lib/i18n/{en,zh}/<脚本名>.sh` 的词条 key；Python 词条在 `lib/i18n.py`。新增或改 key 时双向同步 en / zh，`release.sh --check` 会校验差集和英文表漏翻。
- CLI 默认英文，`--lang zh` / `HKW_LANG=zh` 可切中文；站点与 README 默认中文。文档通常维护英文原文和 `.zh-CN.md` 镜像，不要只改一种语言。
- 公开文档统一产品口径：一个 Hekouwang Terminal，Lite / Pro 是本地版本，按次生成是云端使用方式，Skill 是可选入口，渠道不是独立品牌。核心卖点是一份色板统一多个终端与 CLI 工具链；不要把 Lite / Pro 写成基础 / 完整 Skill，也不要声称 GUI、Homebrew 或全局自动安装已存在。
- 色值只改 `palettes/*.py` 等真源，再跑生成器；不要手改生成的主题 JSON、Ghostty / Warp / ecosystem 文件。
- 主题旧名映射须同时修改 `config/themes/palettes/__init__.py` 与 `lib/aliases.sh`。公开链接以 `lib/links.sh` 为真源。
- Python 主产品只使用标准库，不自行引入格式化器、类型检查器或新依赖。ShellCheck 注释是现有线索，但仓库没有独立 ShellCheck 门禁；最低语法检查是 `bash -n`，由 `release.sh --check` 批量执行。
- 官网资源本地化，保留离线打开能力。新增文档 / 页面时同时维护生成器输入和必要的 feed、sitemap、双语链接。

## 8. 打包、发布与部署

发布前至少运行相关测试、`./scripts/release.sh --check` 和站点 `--check`。常见命令：

```bash
# 可选：导出一份独立 Lite 快照；目标首次必须为空
./scripts/release.sh --lite <目录>

# Pro overlay：从 edition/ 按 PAID_PATHS 白名单打包并验包
./scripts/release.sh --pack

# Lite ClawHub 瘦身包：剔除站点、维护工具、Pro 能力与重复手册（在线文档保留），并生成确定性 zip
./scripts/pack-skill-zip.sh dist/clawhub/hekouwang-terminal-lite-skill-<版本>.zip
```

`release.sh --update` 会对已有目标仓执行 `rsync -ac --delete`，目标必须是干净 git 仓；运行前确认路径和未提交改动。它不会自动提交。`release.sh --tag` 会创建并推送 tag，不得移动已有 tag；`--meta` 与 `--release` 已退役。

当前渠道流程：

- **GitHub / Pages**：公开 Lite 直接推主仓 `main` 的 `origin`，Pages 来源为 `docs/`。推送和发布属于外部副作用，须由用户明确要求。
- **SkillPay**：Pro 只从 `edition/` 打 overlay zip；`listing-skillpay.md` 应与当版商品文案保持一致。
- **ClawHub**：只发 Lite 瘦身包，遵守 `.clawhubignore` 与 `pack-skill-zip.sh` 双重排除；Pro 不在此渠道。
- **SkillHub**：只发 `services/terminal-402/client/` 按次包，版本独立；不要混入服务端、密钥或 Pro 全集。
- **服务端**：在 `services/terminal-402/` 运行 `build-image.sh <版本>`，用临时上下文构建 `linux/amd64` Docker 镜像，镜像以非 root 用户运行。生产部署按 `ops/DEPLOY.md` 使用持久化 `data/`、只读 `keys/` 和反向代理；`--push`、服务器 `up -d` 均需明确授权。

新增付费文件时，同步审查 `scripts/release.sh` 的 `PAID_PATHS`、根 `.gitignore`、`edition/` 真源以及必要的 `.clawhubignore` / 打包排除规则。新增内部物料不得进入安装包。`dist/` 只保留当前渠道当前版本产物。

## 9. 安全与高风险操作

- 安装、迁移、换肤、同步导入、更新、卸载和 `doctor --fix` 都可能修改真实 `$HOME`、macOS `defaults`、launchd、Homebrew 包、Git 配置或编辑器扩展。没有用户明确要求时不要执行写操作，先用 `--dry-run` / `--plan` / 报告模式。
- `hkw install`（底层 `install.sh`）会备份后覆盖 `~/.zshrc`；已有自定义配置必须先 `hkw migrate`。卸载也应先 dry-run，不能只删文件而不还原备份。
- Homebrew、oh-my-zsh、iTerm2 Shell Integration 的官方安装脚本必须先下载到临时文件并打印 SHA-256；只有用户明确同意联网执行时才使用 `HKW_ASSUME_YES=1`。不要改成 `curl ... | bash`。
- `setup-cli.sh` 只处理通过 `--config` 显式传入的文件，只改 `theme` 字段并备份；不要添加隐式配置目录扫描。
- 不在主仓提交 `edition/`、`roadmap/`、`services/*/` 或本地 overlay，不给它们加公开 remote。公开主仓不能夹带 Pro 源码、品牌金标、个人导入主题、真实 IP、家目录或密钥。
- 服务端生产必须 `MOCK_BILLING=0`，密钥文件权限 600，以只读卷挂载；订单库放持久卷并定期备份。客户端不签名、不存密钥、不打印 `Payment-Proof` 原文。
- 服务价格单位为分，登记价、`SKILLHUB_PRICE_FEN` 和展示价必须一致。不要通过降低校验、放宽金额或跳过履约确认来让测试变绿。

## 10. 完成改动前的检查清单

1. 只改了任务所需文件，没有把手改生成物、本地 overlay、缓存、状态或构建产物混入 diff。
2. 主产品改动通过相关 Bash 测试、视觉门禁和 `release.sh --check`；服务改动通过其 Python / Node 契约测试。
3. 修改色板后重新生成并审计；修改预览后只在预期时重拍金标；修改站点真源后重跑对应生成器和 `--check`。
4. 中英文词条、双语文档、主题别名、版本号和公开链接按上述同步规则处理。
5. 用 `git status --short` 和 `git diff` 复核主仓；若改了独立仓，再分别用 `git -C edition status --short` 或 `git -C services/terminal-402 status --short` 检查。
6. 未执行未授权的 push、tag、镜像推送、真实支付或生产部署。
