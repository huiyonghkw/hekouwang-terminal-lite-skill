# 渠道与版本矩阵

> 组织标准：`~/.user-agents/standards/huiyonghkw/skills/skill-structure.md`  
> 付费化：`~/.user-agents/standards/huiyonghkw/skills/skill-monetize.md` · playbook：`…/skill-monetize-playbook.md`  
> 交付质量：`…/skill-delivery-quality.md`  
> OpenCoder：`~/.user-agents/standards/huiyonghkw/channels/channel-opencoder.md`  
> 本仓特例见 [`STRUCTURE.md`](STRUCTURE.md)。公开面 = **策略 A（Lite 引流）**。  
> 双产物版本：根 `VERSION` = `edition/VERSION`（`release.sh --check`）。  
> 按次产物真源：`services/terminal-402/dist/<version>/`；渠道镜像可放 `dist/skillhub/`（须同哈希）。  
> 最后更新：2026-12-02（含 OpenCoder 净化首包）

## 一、三个产品

| # | 产品 | slug | 许可 |
|---|---|---|---|
| 1 | 免费版 | `hekouwang-terminal-lite-skill` | MIT |
| 2 | 专业版 | `hekouwang-terminal-skill` | Proprietary（overlay zip） |
| 3 | 按次生成 | `hekouwang-terminal-generate-paid` | Proprietary（独立版本线） |

## 二、版本线

| 线 | 真源 | 渠道 |
|---|---|---|
| 技能双产物 | 根 / `edition/VERSION` = **3.0.8** | ClawHub、GitHub Pages、SkillPay、OpenCoder（净化同号） |
| 按次 | `services/terminal-402/` = **0.1.3**（服务镜像 **0.2.1**） | SkillHub |

## 三、渠道矩阵

| 渠道 | 产品 | 包 / 源 | 价格 | 本机包 | 线上状态 |
|---|---|---|---|---|---|
| SkillPay | 专业版 | `edition/` → `./scripts/release.sh --pack` | ¥14.9 / 季度，不自动续费 | `dist/skillpay/…-3.0.8-paid.zip` + `skillpay.md` | 在售 **v2 / 内版 3.0.7**；本机已备 3.0.8 |
| ClawHub | 免费版 | `pack-skill-zip.sh` + `.clawhubignore` | 免费，MIT | `dist/clawhub/…-lite-skill-3.0.8.zip` | 已提交 **3.0.8**（pending scan） |
| OpenCoder | 免费版净化 | `pack-opencoder-zip.py`（自 ClawHub zip） | 免费，MIT | `dist/opencoder/…-3.0.8-opencoder.zip` + 材料 | **本地候选**；未提交审核 |
| SkillHub | 按次 | `services/terminal-402/client/` → `pack-client-zip.sh` | ¥2.99 / 次 | 真源 `services/terminal-402/dist/0.1.3/…`；渠道 `dist/skillhub/…-0.1.3.zip` + `skillhub.md`（哈希一致） | 商店页仍 **0.1.0**；须人工上传 **0.1.3** |
| GitHub / Pages | 免费版 | 主仓 `main`；Pages = `docs/` | 免费 | 不经 zip | 以 Pages 为准 |

**专业版不在 ClawHub / OpenCoder。免费版不在支付宝。SkillHub 上的不是专业版完整脚本包。**  
**OpenCoder 包禁止站外分发与购买引导；不得用其他渠道线上状态代替本渠道回读。**

## 四、现况（2026-12-02）

| 项 | 状态 |
|---|---|
| 主仓 | Lite **3.0.8** |
| Pro | `edition/` **3.0.8**；本机已打 paid zip |
| OpenCoder | 净化 Lite **3.0.8** 本机候选（自测 PDF + 16:9 媒体齐） |
| 按次客户端 | **0.1.3**（保留 `/terminal-402-service` path） |
| 按次服务 | 现网 `0.2.1`，`MOCK_BILLING=0`，真人付通 |
| 公开推送 | 直接推主仓；Pages = `docs/` |
| 成熟度 | L2+（冲 L3 运营面） |

## 五、`dist/<channel>/`

渠道轴；只保留当前版 zip + 当版填写材料；不强制 SHA256SUMS / MANIFEST。索引见本机 `dist/README.md`（不进 git）。

## 六、发版摘要

1. 同步根与 `edition` 版本号；`--check`。  
2. Pro：改 listing → `--pack` → 核对 `dist/skillpay/skillpay.md`。  
3. Lite/ClawHub：`pack-skill-zip.sh`。  
4. OpenCoder：先有 ClawHub zip → `python3 scripts/pack-opencoder-zip.py --force --run-selftest-on-out` → 核对 `dist/opencoder/opencoder.md`。  
5. 按次：`services/terminal-402` → `pack-client-zip.sh`（真源 + 自动镜像 `dist/skillhub/`，填写材料 `skillhub.md`）。  
6. 公开 Git：`git push origin`（主仓）。  
7. 本机调 Pro：`dev-overlay-from-edition.sh`（勿提交叠回文件）。

## 七、SkillHub / OpenCoder 备注

| 项 | 状态 |
|---|---|
| SkillHub 商店页 | https://skillhub.cn/skills/indiv-huiyonghkw/hekouwang-terminal-generate-paid （仍显示 0.1.0） |
| SkillHub 应上架 | **0.1.3**（`dist/skillhub/skillhub.md` + 扁平根 ZIP） |
| OpenCoder 上传 zip | `dist/opencoder/hekouwang-terminal-lite-skill-3.0.8-opencoder.zip` |
| OpenCoder 材料 | `opencoder.md`、`self-test-report.pdf`、`media/*-1600x900.png` |
