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
| 技能双产物 | 根 / `edition/VERSION` = **3.0.18**（修复候选） | ClawHub、SkillPay、OpenCoder；**Pages 公开角标暂留 3.0.8**（见下） |
| 按次 | `services/terminal-402/` = **0.1.3**（服务镜像 **0.2.1**） | SkillHub |

## 三、渠道矩阵

| 渠道 | 产品 | 包 / 源 | 价格 | 本机包 | 线上状态 |
|---|---|---|---|---|---|
| SkillPay | 专业版 | `edition/` → `./scripts/release.sh --pack` | ¥14.9 / 季度，不自动续费 | `dist/skillpay/…-3.0.8-paid.zip` + `skillpay.md` | 在售 **v2 / 内版 3.0.7**；本机已备 3.0.8 |
| ClawHub | 免费版 | `pack-skill-zip.sh` + `.clawhubignore` | 免费，MIT | `dist/clawhub/…-lite-skill-3.0.18.zip` | **3.0.8–3.0.17** 需复核；**3.0.18** A.I.G 0 findings，具体安全问题已修，余 SkillSpector 解析限制，待平台人工复核 |
| OpenCoder | 免费版净化 | `pack-opencoder-zip.py`（自 ClawHub zip） | 免费，MIT | `dist/opencoder/…-3.0.8-opencoder.zip` + 材料 | **本地候选**；未提交审核 |
| SkillHub | 按次 | `services/terminal-402/client/` → `pack-client-zip.sh` | ¥2.99 / 次 | 真源 `services/terminal-402/dist/0.1.3/…`；渠道 `dist/skillhub/…-0.1.3.zip` + `skillhub.md`（哈希一致） | **0.1.3 已上线** https://skillhub.cn/skills/indiv-huiyonghkw/hekouwang-terminal-generate-paid |
| GitHub / Pages | 免费版 | 主仓 `main`；Pages = `docs/` | 免费 | 不经 zip | **公开角标 / CHANGELOG-OSS 暂留 3.0.8**；待 ClawHub **无 Needs review** 再升网页 |

**专业版不在 ClawHub / OpenCoder。免费版不在支付宝。SkillHub 上的不是专业版完整脚本包。**  
**OpenCoder 包禁止站外分发与购买引导；不得用其他渠道线上状态代替本渠道回读。**

## 四、现况（2026-12-02）

| 项 | 状态 |
|---|---|
| 主仓 / Pro | Skill **3.0.18**（剔 `AGENTS.md` 假阳性）；**官网暂不展示 3.0.18** |
| OpenCoder | 净化 Lite 随 ClawHub 同号重打（本机候选） |
| 按次客户端 | **0.1.3 已上线**（保留 `/terminal-402-service` path） |
| 按次服务 | 现网 `0.2.1`，`MOCK_BILLING=0`，真人付通 |
| Pages 闸门 | 仅当 ClawHub 审核 **Pass / 无 Needs review** 后，才把 `CHANGELOG-OSS` + `docs/` 角标升到 3.0.18 并推 Pages |
| 成熟度 | L2+（冲 L3 运营面） |

### 待公开的 3.0.18 变更（暂不进 CHANGELOG-OSS / 官网）

- ClawHub 瘦身包强制剔除 `AGENTS.md` 等仓务/付费文案（打包兜底删除并自检缺席），避免按次计费说明与 `curl|bash` 禁令字面触发假阳性
- 修复卸载 dry-run 写备份、同名备份覆盖、迁移漏保留个人 `source/export`、共享 Ghostty 配置删除
- 安装脚本只从官方上游获取，不再经第三方代理；shell 启动不再自动下载插件；默认 doctor 不执行 `~/.zshrc`
- 回滚清单先完整校验再写入并收紧路径白名单；主题生成清理只删已知产物，保留未识别文件
- `unlock --rollback --dry-run` 只预演不写盘；镜像只在 `CN=1` 安装进程启用，不写入持久 shell 配置
- Warp 只清理带生成标记的孤立主题；Git 卸载只移除精确 delta 引用；更新/同步保留不同的本机 Starship 配置
- 迁移剔除混合段落中的 local 自引用、拒绝已有递归、保留插件列表；验证只查语法不执行配置，失败完整回滚
- 卸载仅删除仍与安装值完全一致的 iTerm2 设置和 Shift+Enter 映射，用户后续修改与无关设置保留
- 迁移对复合自引用拒绝写盘，其它复合 shell 行全部保留，避免连带删除个人命令
- `doctor --profile` 移除真实配置执行与 zprof 取样，改为只读 `zsh -n` 语法检查
- `theme.sh` 未知尾随选项及缺值 `--font` 直接报错，不再忽略后执行换肤
- 事务快照全部保留，不再自动删除旧恢复点；ClawHub 包移除重复手册并改在线链接，代码块从 121 降至 23，避开 SkillSpector 64 块分析预算
- `sync --export` 拒绝符号链接与越界路径，防止项目外文件进入归档；locale 只提供未设置时的默认值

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
| SkillHub 商店页 | https://skillhub.cn/skills/indiv-huiyonghkw/hekouwang-terminal-generate-paid · **0.1.3 已上线** |
| SkillHub 本机包 | `dist/skillhub/…-0.1.3.zip` + `skillhub.md`（与真源同哈希） |
| OpenCoder 上传 zip | `dist/opencoder/hekouwang-terminal-lite-skill-3.0.8-opencoder.zip` |
| OpenCoder 材料 | `opencoder.md`、`self-test-report.pdf`、`media/*-1600x900.png` |
