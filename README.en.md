<h1 align="center">Hekouwang Terminal</h1>
<p align="center"><sub>会勇禾口王·终端工作台 · product guide · deep manual <a href="docs/manual.md">docs/manual.md</a> · optional AI entry <code>SKILL.md</code></sub></p>

<p align="center">
  <b>One palette for multiple terminals and the whole command-line tool chain.</b><br>
  <b>Hekouwang Terminal</b> is a macOS terminal theme generator and configuration manager: 7 factory themes (3 community themes in Lite, 4 more brand themes in Pro), plus a 463-scheme importer from Ghostty.<br>
  Run <code>./bin/hkw</code> directly — no Agent required. Visual audits, font calibration, previews and rollback keep changes safe.
</p>

<p align="center">
  <b>English</b> · <a href="README.md">简体中文</a>
  · <a href="https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/index.html?lang=en"><b>Product home</b></a>
  · <a href="https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/guide/index.html?lang=en">Docs</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/free-3%20community%20themes-06a88c">
  <img src="https://img.shields.io/badge/7%20factory%20themes-%2B%20463%20imports-6a45e0">
  <img src="https://img.shields.io/badge/license-MIT-00d4aa">
</p>

```bash
git clone https://github.com/huiyonghkw/hekouwang-terminal-lite-skill.git
cd hekouwang-terminal-lite-skill
./bin/hkw install --dry-run   # preview files and settings; drop --dry-run to apply
```

The local repository entry point is `./bin/hkw`. You may put `bin/hkw` on your `PATH` yourself and then use `hkw`; the project does not provide a Homebrew formula or install a global command automatically.

<p align="center">
  <img src="docs/images/cmp-iterm2-free.png" width="49%" alt="Free tier: eza, bat and git diff each speak their own color language, none matching the background">
  <img src="docs/images/cmp-iterm2-paid.png" width="49%" alt="Paid tier: all four generated from one palette">
</p>

<p align="center"><sub>Same machine, same commands — free on the left, paid on the right</sub></p>

`eza` lists the directory, `cat` reads the code, `git diff` shows the change. Not one command changed.
The left side is not "ugly colors" — Monokai is a classic, delta's red/green is the factory default. The problem is three tools each speaking their own dialect, none matching the terminal background.
On the right, all four come out of one palette, so they are family.

If iTerm2 is all you use, the free build is enough. If you want `ls` / `cat` / `git diff` to match the terminal too, see section 7.

---

## 1. What you are probably stuck on

Since CLI agents like Claude Code showed up, the time I spend in the terminal has roughly doubled.
It used to be a place where you typed two commands and left. Now it is the main surface where I work with AI: four tabs, four jobs, output scrolling by, and I need to see at a glance which one errored, which finished, which is still spinning.

My five-year-old setup was built for typing commands, not for watching AI work:

- Four tabs look identical — I cannot tell which job is which
- Agents dump hundreds of log lines; `ERROR` and normal output share one color
- A multi-line prompt for the AI — Enter submits instead of inserting a newline
- Daylight by the window, or a projector in a meeting — a dark background is unreadable
- Once it finally feels right, a new Mac means starting the clicks over

This skill is aimed at exactly those gaps. **Whatever I can do with AI, I run first, then write it into a script** — this is the terminal I use every day, not a demo machine.

Triggers ships with the profile as four rules: `ERROR` / `WARN` / `SUCCESS` each get a background, and `Password:` opens the iTerm2 password manager.

## 2. Not another dotfiles repo

1. **Measured, not eyeballed** — contrast, diff lightness separation and color-blind separation are constraints at generation time, not adjustments after the fact. The visual audit can be re-run at any time.
2. **A restyle you can roll back** — `./bin/hkw theme plan <theme>` lists every managed file and writes nothing; a failed write restores automatically; all snapshots are kept, and `./bin/hkw theme rollback` returns to the previous state.
3. **One palette, fanned out** — switching themes never touches `.zshrc`: every tool reads a fixed `current/` directory, so a switch only replaces its contents.
4. **Optical font calibration** 〔Pro〕 — reads the font's metrics table to compute glyph-box drift and checks that a CJK character (U+4E00) is exactly two cells wide. "Install a Nerd Font" is not the same thing.
5. **AI is an optional amplifier** — everyday work runs directly through `./bin/hkw`. If you install the Agent Skill, you can also say "switch to a light theme" or "why is startup slow" and let the agent drive the same capabilities and explain the result.

One palette going out looks like this (iTerm2 is the only free target — the rest is paid):

```text
config/themes/palettes/brand.py        one palette: 16 ANSI slots + semantic surfaces
        ├─ iTerm2 / Ghostty / Terminal.app      all 7 themes
        ├─ Warp / Tabby                         5 of 7
        ├─ cmux                                 sidebar tint
        └─ bat / fzf / eza / delta / tmux / VS Code
```

## 3. Evidence

### 7 factory themes

| Theme | Base | Tier |
|---|---|---|
| Catppuccin Mocha | dark | free |
| Tokyo Night | dark | free |
| Gruvbox Dark | dark | free |
| Ember | dark | paid |
| Voltage | dark | paid |
| Parchment | light | paid |
| Ledger | light | paid |

The importer is separate: Ghostty ships 463 schemes, and once imported, the same scheme spreads across the whole chain above 〔paid〕.

### Terminal coverage

| Terminal | 7-theme coverage | Notes |
|---|---|---|
| iTerm2 | 7/7 | the free build's target; Dynamic Profile applies on save |
| Ghostty | 7/7 | config as a file, reload to apply |
| Terminal.app | 7/7 | exports a `.terminal` descriptor |
| Warp | 5/7 | missing Catppuccin Mocha and Tokyo Night: Warp's theme YAML cannot express their slots |
| Tabby | 5/7 | same |
| cmux | sidebar | terminal rendering is Ghostty's; Hekouwang Terminal only tints the sidebar |

The gaps are labeled as gaps: better an honest boundary than a lookalike scheme that quietly drifts.
The free build covers iTerm2 with the 3 community themes only; every other combination in this table is paid.

### Audit thresholds

The visual audit runs constraints baked into the generator, not a human squinting at a screenshot:

| Check | Threshold |
|---|---|
| Body slots 1–6 against background | ≥ 4.5:1 (WCAG AA) |
| Emphasis slots 9–14 against background | ≥ 6.0:1 |
| Dim slot 8 against background | ≥ 3.0:1 |
| Diff add/remove background separation | ΔL ≥ 0.025, still distinct in grayscale |
| Red vs green under color-blind simulation | ΔE ≥ 0.03 |
| Neutral ladder surface / overlay / border | 1.12 / 1.22 / 1.35, with fg against surface ≥ 4.5:1 |

<p align="center">
  <img src="docs/images/doctor-status.webp" width="82%" alt="doctor.sh --status: theme / auto / node / optical / scene / semantic">
</p>

> `./bin/hkw doctor --status` shows what is pinned. Full checkup is `./bin/hkw doctor`. On Lite, unavailable Pro capabilities are labeled Pro — that is not a broken install.

## 4. What Lite gives you

Lite is not a demo: it is a complete local iTerm2 configuration edition. The differences are theme count, terminal and tool-chain coverage, and enhancements such as scenes.

- **3 community themes**: Catppuccin Mocha / Tokyo Night / Gruvbox Dark
- **Minimal chrome**: no title bar, border or scrollbar, plus blur — written by the installer via `defaults write`
- **Log coloring**: `ERROR` / `WARN` / `SUCCESS` / `Password:` as four Triggers rules in the profile
- **Semantic Cmd-click**: `path:line`, Git SHA and `localhost:port` open on click
- **Shift+Enter inserts a newline** instead of submitting — built for multi-line prompts
- **Modern CLI set**: eza / bat / delta / fzf / zoxide / atuin / starship
- **A checkup that repairs itself**: `./bin/hkw doctor --status` / `--fix` / `--profile`
- **Safe install and removal**: `./bin/hkw install --dry-run`, `./bin/hkw migrate` for an existing setup, `./bin/hkw uninstall` to restore from backup
- **Optional Agent Skill**: an agent can also drive install / theme / doctor / sync / uninstall; none of the features above require the Skill

## 5. Installation

Prerequisites: a Mac (Apple silicon or Intel), network access, and the ability to copy-paste into Terminal.

| Your situation | Use |
|---|---|
| New Mac, or no custom `~/.zshrc` | `HKW_ASSUME_YES=1 ./bin/hkw install` |
| **Already have your own `.zshrc`** | `./bin/hkw migrate` first |

Installation overwrites `~/.zshrc` (after backing it up). Years of aliases belong in migration: they move into `~/.zshrc.local`, then the template loads them.

When Homebrew / oh-my-zsh are missing, the installer downloads their official installers to a temp file and prints the SHA-256. **It does not run them by default**; add `HKW_ASSUME_YES=1` once you are fine with that. These are installation dependencies, not a Hekouwang Terminal Homebrew package.

```bash
git clone https://github.com/huiyonghkw/hekouwang-terminal-lite-skill.git
cd hekouwang-terminal-lite-skill

./bin/hkw migrate             # report only
./bin/hkw migrate --apply     # apply after you confirm

./bin/hkw install --dry-run   # preview files, settings, and the hard no-touch list
HKW_ASSUME_YES=1 ./bin/hkw install
```

Mainland China network stuck at `portable-ruby` / `SSL_ERROR_SYSCALL`:

```bash
CN=1 HKW_ASSUME_YES=1 ./bin/hkw install
```

Roughly: Homebrew → iTerm2 + fonts → CLI → oh-my-zsh → theme (ecosystem match is Pro) → `.zshrc` → three GUI settings → checkup.
Installation is idempotent, so re-runs are safe. At the end it prints a completion line and runs doctor automatically.

**Rollback**: `~/.zshrc` is backed up under `~/.hekouwang-terminal-backups/`. Run `./bin/hkw uninstall --dry-run` to see what would be restored, then `./bin/hkw uninstall`.

## 6. The commands you use daily

| Tool | One line | How |
|---|---|---|
| **starship** | Prompt: directory / git branch / last command duration | automatic |
| **eza** | File listings with icons | just type `ls` |
| **bat** | `cat` with highlighting and line numbers | `cat filename` |
| **delta** | Diffs with syntax highlighting | `git diff` |
| **fzf** | Fuzzy-find everything | `Ctrl+T` files, `Alt+C` directories |
| **zoxide** | Jump by a word | `z keyword` |
| **atuin** | Full-text history search | `Ctrl+R` |

One more for AI: **`Shift + Enter` inserts a newline without submitting**.

Semantic layer: `Cmd-click` a `path:line` to open the editor, a Git SHA to run `git show`, a `localhost:3000` to open the browser.

Everyday product management also goes through the CLI:

```bash
./bin/hkw --version
./bin/hkw capabilities          # inspect Lite / Pro capabilities; add --json for machine-readable output
./bin/hkw theme list
./bin/hkw theme preview ember
./bin/hkw theme plan ember
./bin/hkw theme apply ember
./bin/hkw theme rollback
./bin/hkw doctor --status       # add --json for machine-readable output
```

All shortcuts → [`references/shortcuts.md`](references/shortcuts.md)

## 7. Pro locally and cloud generation per call

Lite and Pro are two local editions of the same Hekouwang Terminal, not a “basic Skill” and a “full Skill” as separate products.

| | Lite (MIT) | Pro |
|---|---|---|
| Themes | 3 community | + 4 brand (2 light) + importer (Ghostty's 463) |
| Terminals | iTerm2 | iTerm2 / Ghostty / Terminal.app at 7/7; Warp / Tabby at 5/7; cmux sidebar |
| Tool chain | — | bat / fzf / eza / delta / tmux / VS Code in the same colors |
| Optical calibration | — | glyph-box drift + CJK two-cell width, three density steps |
| Scenes | — | daily / focus / present / record / remote |
| Workspaces | — | `cd` into a project, the tab recolors and prints its name |
| Follow system light/dark | — | Pro |
| Optional Agent Skill | Lite protocol | Pro protocol and paid-capability guidance |
| Updates and support | GitHub Issues | one year of updates + group Q&A |

After buying Pro, install the ZIP from the Lite repository directory — no manual overlay or generator run:

```bash
./bin/hkw pro install <pro.zip>
./bin/hkw theme apply ember
# To roll back a Pro upgrade: ./bin/hkw pro rollback
```

**Pro**: Alipay [SkillPay](https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/index.html?lang=en) quarterly subscription (¥14.9/quarter, no auto-renew, ≈¥59.6/year). If you only need occasional theme generation or optical prescriptions, Tencent [SkillHub](https://skillhub.cn/skills/indiv-huiyonghkw/hekouwang-terminal-generate-paid) offers **cloud generation per call** for the same product (¥2.99/call, v0.1.3 live). It is not the full local Pro edition or a third user-facing brand. Buy only through the platforms — see [product home](https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/index.html?lang=en).

## 8. Maintenance

```bash
./bin/hkw doctor            # checkup (section 0 is the state dashboard)
./bin/hkw doctor --status   # dashboard only: theme / auto / node / optical / scene / semantic / visual / Ghostty reload
./bin/hkw doctor --parity   # source-palette consistency report (read-only)
./bin/hkw doctor --fix      # repair item by item after you confirm
./bin/hkw doctor --profile  # statically validate shell syntax without executing configuration

./bin/hkw update            # update (git install)
./bin/hkw sync              # machine migration

./bin/hkw uninstall         # restore from backup + GUI factory reset
./bin/hkw uninstall --dry-run
```

Scenes, fonts and sync use `./bin/hkw scene`, `./bin/hkw font` and `./bin/hkw sync`. `setup-cli` is not part of the `hkw` contract; to change an explicitly selected AI CLI config, still use `scripts/setup-cli.sh --config <file>`.

Put personal aliases and `PATH` entries in `~/.zshrc.local` (the template loads it). Do not edit template sections that get overwritten.

## 9. Limits, FAQ and license

- **Warp / Tabby are 5/7**: Catppuccin Mocha and Tokyo Night are missing because Warp's theme YAML cannot express their slots. Not an oversight.
- **cmux is sidebar only**: terminal rendering belongs to Ghostty; Hekouwang Terminal does not take it over.
- **macOS only**: iTerm2, Ghostty and Terminal.app are macOS apps.
- **Bring your own font**: no font files are distributed. Missing Nerd Font glyphs show up as `?`; install any Nerd Font.
- **`cat` colors are separate**: when bat cannot recognize a theme it **does not error** — it silently falls back to its own colors, which looks like "terminal, fzf and git diff are right, only `cat` is different". The first switch pauses a few seconds to build the cache; do not interrupt it.
- **`cat file | head` is a bad color test**: the pipe drops bat into plain-text mode. Run `cat file` directly.
- **Imported themes stay on your machine**: schemes pulled in by `import.sh` are not part of the product and do not ship with updates.
- **Workspaces need Shell Integration**: per-project tab colors rely on iTerm2's APS path matching.

Full FAQ, tmux `-CC`, Triggers, Shell Integration → [`docs/manual.md`](docs/manual.md) (中文: [`docs/manual.zh-CN.md`](docs/manual.zh-CN.md)).
Docs site: [install](https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/guide/install.html?lang=en) · [themes](https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/guide/theme.html?lang=en) · [terminal coverage](https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/guide/terminals.html?lang=en) · [semantic layer](https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/guide/semantic.html?lang=en) · [doctor](https://huiyonghkw.github.io/hekouwang-terminal-lite-skill/guide/doctor.html?lang=en)

| Also | Go to |
|---|---|
| Shortcuts | [`references/shortcuts.md`](references/shortcuts.md) |
| Changelog | [`CHANGELOG.md`](CHANGELOG.md) |
| 简体中文 | [`README.md`](README.md) |

### License

Free build: [MIT](LICENSE) — use it, change it, ship commercial work with it. Paid pieces are covered by the license inside the paid package.
