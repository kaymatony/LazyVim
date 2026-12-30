# Custom LazyVim IDE — Systems, Web & Cybersecurity Handbook

> A lean, modular Neovim IDE built on **LazyVim (v14/v15+)**, designed from the ground up for **C/C++ Systems, Python/TypeScript Web Development, and Cybersecurity workflows** (Web AppSec, Digital Forensics, Reverse Engineering, and CVE Patch Auditing).

Instead of cloning a generic starter template and leaving 90% of it untouched, this repository treats Neovim configuration like an engineering spec: every layer is broken down into numbered, self-contained sections—explaining **what** is installed, **why** it was chosen over alternatives, **where** it lives in the tree, and **how** it is used in daily workflows.

---

## Table of Contents

- [0. Prerequisites](#0-prerequisites)
- [1. Foundation](#1-foundation)
- [2. UI & Aesthetics](#2-ui--aesthetics)
- [3. Navigation & Files](#3-navigation--files)
- [4. Syntax, Languages & LSP](#4-syntax-languages--lsp)
- [5. Debugging & Async Tasks](#5-debugging--async-tasks)
- [6. Version Control & Patch Auditing](#6-version-control--patch-auditing)
- [7. Cybersecurity & Systems Workflow Helpers](#7-cybersecurity--systems-workflow-helpers)
- [8. Basic Cases & End-to-End Workflows](#8-basic-cases--end-to-end-workflows)
- [9. Keymap Reference, Healthcheck & Sources](#9-keymap-reference-healthcheck--sources)

---

## 0. Prerequisites

Before cloning this configuration, ensure the base environment has the core binaries that Neovim, Treesitter, Mason, and the security helpers rely on.

### 0.1 Neovim
- **Neovim `>= 0.11.2`** (required by modern LazyVim v15+, native `vim.lsp.config`, and `mason.nvim` v2).

### 0.2 CLI Tools
- **Core:** `git`, `curl`, `unzip`, `ripgrep` (`rg`), `fd`, `tree-sitter` CLI
- **Build & Systems:** `gcc` / `g++` (or `clang`), `make`, `bear` *(optional, generates `compile_commands.json` for `clangd`)*
- **Runtimes:** `python3` (+ `venv`), `node` + `npm`
- **Git & Security Helpers:** `lazygit`, `xxd` *(required for `hex.nvim`)*, `jq` *(optional, pretty-prints JSON in `:SecJwtDecode`)*

### 0.3 Font & Terminal (WezTerm on Windows + WSL2)
- Install a **Nerd Font** (e.g., *JetBrainsMono Nerd Font Mono*) in your terminal emulator so icons, git signs, and `which-key` glyphs render crisply.
- On **Windows + WSL2**, **WezTerm** (`winget install wez.wezterm`) is recommended for GPU rendering and Kitty Graphics Protocol support. Minimal `~/.wezterm.lua`:

```lua
local wezterm = require("wezterm")
local config = wezterm.config_builder()
config.default_domain = "WSL:Ubuntu"
config.font = wezterm.font("JetBrainsMono Nerd Font Mono")
config.font_size = 11.5
config.enable_kitty_graphics = true
config.colors = { background = "#181616" }
config.hide_tab_bar_if_only_one_tab = true
return config
```

### 0.4 Git & Installation
Manage the Neovim config directory directly as a Git repository:

```bash
# Linux / WSL / macOS
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null || true
git clone https://github.com/kaymatony/LazyVim.git ~/.config/nvim
nvim
```

```powershell
# Windows PowerShell
git clone https://github.com/kaymatony/LazyVim.git "$env:LOCALAPPDATA\nvim"
nvim
```

On first launch, `lazy.nvim` bootstraps itself, installs all plugin flows, and `mason.nvim` fetches the declared LSPs, formatters, and debug adapters automatically.

---

## 1. Foundation

### 1.1 Layout
The configuration is split cleanly by responsibility so you can read, audit, or disable any flow without untangling a monolithic file:

```text
~/.config/nvim/
├── init.lua                        # Entry point -> require("config.lazy")
├── lazyvim.json                    # LazyVim metadata (extras declared explicitly in lazy.lua)
├── .stylua.toml                    # Lua formatting rules (2-space indent, 120 cols)
├── .github/workflows/
│   └── antigravity-docs-sync.yml   # Antigravity bot workflow: opens a branch + PR when Lua configs change
├── scripts/
│   └── antigravity_readme_bot.py   # Zero-dependency Antigravity bot script to sync README.md safely
├── examples/
│   └── api-audit.http              # Sample .http file for Web Security / IDOR testing
└── lua/
    ├── config/
    │   ├── lazy.lua                # lazy.nvim bootstrap + LazyVim core/extras + security commands
    │   ├── options.lua             # Editor behavior, completion/picker engines, persistent undo
    │   ├── keymaps.lua             # Safe global bindings + <leader>S security shortcuts
    │   └── autocmds.lua            # Per-filetype indentation (C/C++/Py/Make) & custom filetypes
    ├── plugins/
    │   ├── ui.lua                  # Kanagawa Dragon theme, Snacks dashboard, which-key groups
    │   ├── navigation.lua          # oil.nvim, harpoon2, undotree
    │   ├── languages.lua           # Treesitter parsers, Mason binaries, clangd, conform.nvim
    │   ├── debug_and_tasks.lua     # nvim-dap (codelldb/debugpy) & overseer.nvim
    │   ├── security_flows.lua      # hex.nvim, kulala.nvim, diffview.nvim
    │   └── ai_antigravity.lua      # Antigravity AI Chat & inline coding (codecompanion.nvim + Gemini API)
    └── security/
        └── commands.lua            # Pure-Lua commands (:SecHash, :SecJwtDecode, :SecBase64*, :SecBuildAsan)
```

### 1.2 Bootstrap & Declarative Extras
[`lua/config/lazy.lua`](lua/config/lazy.lua) bootstraps `folke/lazy.nvim`, loads `LazyVim/LazyVim`, and explicitly imports 9 LazyVim extras (`lang.clangd`, `lang.python`, `lang.typescript`, `lang.json`, `lang.yaml`, `lang.docker`, `lang.markdown`, `dap.core`, `editor.overseer`) before loading `lua/plugins/*` and registering `require("security.commands").setup()`. Keeping extras explicit in Lua makes the entire setup self-documenting in version control.

### 1.3 Look of the Buffer
Configured in [`lua/config/options.lua`](lua/config/options.lua):
- **Zero-lag UX:** `vim.g.snacks_animate = false` disables smooth-scroll and UI animations so cursor jumps feel instantaneous.
- **Line guides:** Relative line numbers (`relativenumber = true`), persistent `signcolumn = "yes"`, `colorcolumn = "100"`, `scrolloff = 8`, and subtle whitespace markers (`listchars`) so tabs vs. spaces are obvious in Makefiles, Python, and protocol configs.

### 1.4 Search, Files, Clipboard & Persistent Undo
- Smart case-insensitive search (`ignorecase + smartcase`) with live `:substitute` split preview (`inccommand = "split"`).
- Persistent undo (`undofile = true`, `undolevels = 10000`) with swap/backup clutter disabled—paired with `undotree` for branching history.
- **Native WSL2 ↔ Windows Clipboard Bridge:** Automatically detects `vim.fn.has("wsl") == 1` and wires Neovim's `+` / `*` registers to Windows `clip.exe` and PowerShell `Get-Clipboard` with zero external tools required.
- Unused legacy remote plugin providers (`perl`, `ruby`, `node`, `python3`) and `luarocks` (`rocks.enabled = false` in `lazy.lua`) are disabled to keep `:checkhealth` clean and startup fast.

### 1.5 Splits & Filetype Autocmds
Configured in [`lua/config/autocmds.lua`](lua/config/autocmds.lua):
- Splits always open predictably (`splitright`, `splitbelow`).
- `c`, `cpp`, `python`, `asm`, `nasm` enforce 4-space indentation; `make` and `gitconfig` enforce real tabs (`expandtab = false`).
- `.http` / `.rest` files map to `http` (for `kulala.nvim`); `.yar` / `.yara` map to `yara`.
- Auxiliary windows (`qf`, `help`, `man`, `lspinfo`, `checkhealth`, `sec-preview`) close cleanly with `q`.

### 1.6 Core Keymaps
Configured in [`lua/config/keymaps.lua`](lua/config/keymaps.lua):
- Keeps `<C-d>` / `<C-u>` and `n` / `N` centered vertically (`zz`).
- Familiar clipboard ergonomics: **`Ctrl+A`** selects the entire buffer (`ggVG`), **`Ctrl+C`** in Visual mode copies straight to the system/Windows clipboard (`"+y`), and **`<leader>ya`** copies the entire file in one chord (`:%y+`).
- Preserves yank register when pasting over visual selection (`<leader>p`).
- Quickfix navigation (`]q` / `[q`) for stepping through compiler warnings or grep/audit hits.
- Zero collisions with LazyVim defaults (`<C-h/j/k/l>` stay window navigation, `<leader>u*` stays UI toggles).

---

## 2. UI & Aesthetics

Defined in [`lua/plugins/ui.lua`](lua/plugins/ui.lua).

### 2.1 Colorscheme
- **`rebelot/kanagawa.nvim` (`dragon` variant):** Chosen for low glare and high syntactic contrast during long C/C++ debugging and source-auditing sessions (with `lotus` configured as the light fallback).

### 2.2 Snacks Dashboard & Core Utilities
- **`folke/snacks.nvim`** replaces multiple legacy UI plugins with a single lightweight hub:
  - Custom minimalist ASCII dashboard (`KAYMATONY`) with single-key actions (`f` Find File, `g` Live Grep, `r` Recent, `s` Restore Session, `c` Config, `L` Lazy, `q` Quit).
  - `bigfile` enabled automatically so opening large logs, memory dumps, or wordlists does not freeze Treesitter/LSP.
  - `quickfile`, `statuscolumn`, and `words` reference highlighting enabled out of the box.

### 2.3 Which-Key & Blink Cmdline Ergonomics
- **`which-key.nvim` (`helix` preset):** Registers three explicit custom prefixes so every added feature is discoverable via `<Space>`:
  - `<leader>S` → **`security`**
  - `<leader>R` → **`rest / http`**
  - `<leader>h` → **`harpoon`**
- **`blink.cmp` Cmdline Navigation:** Configured so **`↓`/`↑`** or **`Tab`/`Shift+Tab`** scrolls through `:` command completions, and **`Enter`** accepts and executes the highlighted command (`accept_and_enter`), while `preselect = false` guarantees typing `:q` + `Enter` still runs `:q` immediately.
- **`render-markdown.nvim`:** Disables the unused LaTeX math renderer (`latex.enabled = false`) for clean Markdown previews without requiring `pdflatex`.

---

## 3. Navigation & Files

Defined in [`lua/plugins/navigation.lua`](lua/plugins/navigation.lua).

### 3.1 Picker & Sidebar Explorer
- Uses **`snacks.picker`** (`vim.g.lazyvim_picker = "snacks"`) for fuzzy file search (`<leader><space>` / `<leader>ff`) and live grep (`<leader>sg`), and keeps Snacks Explorer on `<leader>e`.

### 3.2 Buffer-First File Manager (`oil.nvim`)
- Bound to `-` (`:Oil`) while keeping `<leader>e` untouched.
- Displays permissions and file sizes (`columns = { "icon", "permissions", "size" }`) and hidden files—useful when inspecting dotfiles, permissions, or restructuring directories like a normal text buffer.

### 3.3 Hot-File Pinning (`harpoon` v2)
- Safely mapped to `<leader>ha` (add), `<leader>hm` (menu), and `<leader>h1`–`<leader>h4` (jump) so it never overrides `<C-h/j/k/l>` window switching.
- Ideal for pinning 3–4 files during an audit (e.g., vulnerable route, auth middleware, PoC script, and test).

### 3.4 Persistent Undo Tree (`undotree`)
- Bound to `<leader>U` (uppercase `U`, avoiding LazyVim's `<leader>u*` prefix) to visually browse and restore non-linear undo branches across sessions.

---

## 4. Syntax, Languages & LSP

Defined in [`lua/plugins/languages.lua`](lua/plugins/languages.lua).

### 4.1 Treesitter Parsers
Pre-installs 25 parsers covering systems, scripting, web, and forensics/config formats:
`asm`, `bash`, `c`, `cpp`, `css`, `diff`, `dockerfile`, `html`, `http`, `javascript`, `json`, `lua`, `make`, `markdown`, `markdown_inline`, `python`, `regex`, `sql`, `toml`, `tsx`, `typescript`, `vim`, `vimdoc`, `xml`, `yaml`.

### 4.2 Language Matrix & Mason Binaries
All servers, linters, formatters, and debuggers are installed automatically via **`mason-org/mason.nvim`**:

| Domain | LSP Server | Formatter / Linter | Debugger (DAP) |
| --- | --- | --- | --- |
| **C / C++** (OS, Sockets, RE) | `clangd` | `clang-format` | `codelldb` |
| **Python** (Backend, Exploits, DFIR) | `basedpyright` | `ruff` (`ruff_format`) | `debugpy` |
| **TypeScript / JS / Web** | `vtsls` | `prettier` | LazyVim TS/JS DAP |
| **Shell / Lua / Docker** | Bash / `lua_ls` | `shfmt`, `shellcheck`, `stylua`, `hadolint` | — |

### 4.3 Per-Server Tuning
- **`clangd`** runs with `--background-index`, `--clang-tidy`, `--header-insertion=iwyu`, `--completion-style=detailed`, and `--fallback-style=llvm` for accurate C/C++ diagnostics and navigation.
- **Python** explicitly selects `basedpyright` + `ruff` in `options.lua` for faster type analysis and linting.

### 4.4 Completion & Formatting
- **Completion:** Uses **`blink.cmp`** (`vim.g.lazyvim_cmp = "blink.cmp"`), LazyVim's modern high-speed completion engine.
- **Formatting:** Managed by **`conform.nvim`** (`clang-format`, `ruff_format`, `prettier`, `shfmt`, `stylua`).

---

## 5. Debugging & Async Tasks

Defined in [`lua/plugins/debug_and_tasks.lua`](lua/plugins/debug_and_tasks.lua).

### 5.1 Debug Adapter Protocol (`nvim-dap` + `nvim-dap-ui`)
- Extends LazyVim's `dap.core` with explicit **`codelldb` Launch** and **Attach to running PID** profiles for C and C++ binaries (useful for debugging socket servers, OS user-space binaries, or fuzz harnesses).
- Python debugging works seamlessly through `debugpy` when Neovim is launched inside the project's virtual environment.

### 5.2 Async Task Runner (`overseer.nvim`)
- Docked cleanly at the bottom (`min_height = 12`, `max_height = 20`) to run `make`, C/C++ builds, Python test suites, or Docker labs asynchronously without blocking the editor (`<leader>ow` to run, `<leader>oo` to toggle).

---

## 6. Version Control & Patch Auditing

Defined in [`lua/plugins/security_flows.lua`](lua/plugins/security_flows.lua) alongside LazyVim's built-in Git tools.

### 6.1 Side-by-Side Diff & CVE Patch Analysis (`diffview.nvim`)
- `<leader>gv` (`:DiffviewOpen`) opens a full side-by-side diff of working changes.
- `<leader>gH` (`:DiffviewFileHistory %`) opens the full commit history of the current file—ideal for studying how open-source maintainers patched past CVEs and performing variant analysis.

### 6.2 LazyGit & Gitsigns
- `<leader>gg` opens LazyGit inside Snacks terminal; inline hunk indicators and blame stay active via LazyVim's built-in `gitsigns.nvim`.

### 6.3 Automated Antigravity Docs-Sync Bot (Branch & PR Workflow)
Defined in [`.github/workflows/antigravity-docs-sync.yml`](.github/workflows/antigravity-docs-sync.yml) and [`scripts/antigravity_readme_bot.py`](scripts/antigravity_readme_bot.py):
- Triggered automatically whenever `init.lua` or `lua/**/*.lua` changes on `main` (or manually via **Actions → Antigravity README Sync Bot → Run workflow**).
- Inspects `lua/**/*.lua` against `README.md` to detect newly added plugins, keymaps, or `:Sec*` commands.
- **Never pushes directly to `main`:** if changes are needed, **Antigravity Bot** creates a new branch (`bot/antigravity-readme-sync-<run_id>`), commits the update, and opens a **Pull Request** into `main` for human review and merge.
- **Setup:** Add `ANTIGRAVITY_API_KEY` in GitHub → **Settings → Secrets and variables → Actions → New repository secret**, and enable **Settings → Actions → General → Allow GitHub Actions to create and approve pull requests**.

---

## 7. Cybersecurity & Systems Workflow Helpers

Defined in [`lua/plugins/security_flows.lua`](lua/plugins/security_flows.lua) and [`lua/security/commands.lua`](lua/security/commands.lua).

### 7.1 Hex Inspection & Byte Patching (`hex.nvim`)
- Press `<leader>Sx` (`:HexToggle`) on any binary sample to inspect ELF/PE headers, magic bytes, or patch bytes directly via `xxd`.

### 7.2 Native HTTP Client (`kulala.nvim`)
- Open any `.http` or `.rest` file (see [`examples/api-audit.http`](examples/api-audit.http)) and run individual requests (`<leader>Rs`), all requests (`<leader>Ra`), or inspect payloads (`<leader>Rp`) for REST development and Web Security authorization testing.

### 7.3 Zero-Dependency Native `:Sec*` Commands
Implemented in pure Neovim Lua in [`lua/security/commands.lua`](lua/security/commands.lua):

| Command | Keymap | Mode | Domain & Purpose |
| --- | --- | --- | --- |
| `:SecHash` | `<leader>Sh` | Normal | **DFIR:** Computes **SHA-256** and **MD5** hashes of the current file. |
| `:SecEntropy` | `<leader>Sn` | Normal | **RE / Forensics:** Computes **Shannon entropy** (0–8 bits/byte) in pure Lua to flag packed/encrypted payloads. |
| `:SecBinInfo` | `<leader>Si` | Normal | **RE:** Runs instant binary triage (`file`, `readelf -h`, `checksec`) into a scratch split. |
| `:SecStrings` | `<leader>Ss` | Normal | **RE / Misc:** Extracts printable ASCII strings (`>= 6` chars) into a searchable scratch split. |
| `:SecAuditSinks` | `<leader>Sg` | Normal | **CVE / AppSec:** Scans workspace with `rg` for dangerous sinks (`eval`, `exec`, `shell=True`, `pickle.loads`, `strcpy`, `memcpy`, etc.) into Quickfix (`]q`/`[q`). |
| `:SecJwtDecode` | `<leader>Sj` | Normal / Visual | **Web Security:** Decodes a JWT (`header.payload.signature`) into a read-only JSON scratch split (`q` to close). |
| `:SecBase64Encode` / `:SecBase64Decode` | `<leader>Se` / `<leader>Sd` | Normal / Visual | **Web / Misc:** Encodes/decodes Base64 & Base64URL in-place. |
| `:SecUrlEncode` / `:SecUrlDecode` | `<leader>Su` / `<leader>SU` | Normal / Visual | **Web Security:** URL-encodes/decodes payloads or log strings in-place. |
| `:SecBuildAsan` | `<leader>Sa` | Normal | **Systems / RE:** Compiles current `.c`/`.cpp` with `-Wall -Wextra -g -O0 -fsanitize=address,undefined`. |

### 7.4 Inline Security Audit Tags (`todo-comments.nvim`)
Extends LazyVim's built-in `todo-comments.nvim` with dedicated audit markers: **`VULN:`** (`CVE`, `EXPLOIT`), **`AUDIT:`** (`CHECK`, `REVIEW`), **`SINK:`**, and **`POC:`**. Mark suspicious lines while auditing a codebase and list all findings across the repo with `<leader>st`.

### 7.5 In-Editor Antigravity AI Chat (`lua/plugins/ai_antigravity.lua`)
Powered by **`olimorris/codecompanion.nvim`** using the Gemini API (`gemini-3-flash-preview`) with streaming Markdown rendering:
- `<leader>ac` — Toggle the **Antigravity AI Chat** vertical split beside your code.
- `<leader>aa` — Open the **Antigravity Action Palette** (explain code, fix diagnostics, review security).
- `<leader>ai` — Run an inline AI prompt directly on a buffer or visual selection.
- `<leader>aA` (Visual) — Send highlighted code directly into the active Antigravity chat buffer.
- **Setup:** Export `GEMINI_API_KEY` (or `ANTIGRAVITY_API_KEY`) in `~/.zshrc`.

---

## 8. Basic Cases & End-to-End Workflows

### Case 1 — C/C++ ASan Build & Live Debugging
1. Generate `compile_commands.json` (`bear -- make` or `cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON`) so `clangd` resolves all project headers.
2. Press `<leader>Sa` to compile with debug symbols + AddressSanitizer/UBSan.
3. Toggle a breakpoint (`<leader>db`), press `<leader>dc`, select **`Launch executable (codelldb)`**, and step with `<leader>dO` / `<leader>di` / `<leader>de`.

### Case 2 — Python Scripting & Backend Debugging
1. Activate the project virtualenv (`source .venv/bin/activate`) before starting `nvim`.
2. Edit with `basedpyright` diagnostics and automatic `ruff` formatting.
3. Set breakpoints (`<leader>db`) and start `debugpy` (`<leader>dc`).

### Case 3 — Web Security API Audit (BOLA/IDOR + JWT)
1. Open [`examples/api-audit.http`](examples/api-audit.http).
2. Place the cursor inside a request block and press `<leader>Rs` to compare User A vs. User B responses inline.
3. Put the cursor on any JWT token and press `<leader>Sj` to inspect its decoded header and claims in a split buffer.

### Case 4 — Binary & Forensics Triage (RE / Misc)
1. Open a binary or artifact file in Neovim and press `<leader>Sx` (`:HexToggle`) to inspect raw bytes.
2. Press `<leader>Sh` (`:SecHash`) to log SHA-256 and MD5 hashes.
3. Visually select encoded payloads in logs or scripts and press `<leader>Sd` to decode Base64/Base64URL inline.

### Case 5 — Open-Source CVE Patch Review & Sink Auditing
1. Open a target repo and press `<leader>gH` on a security-critical file to inspect historical security commits side-by-side.
2. Press `<leader>Sg` (`:SecAuditSinks`) to scan the entire workspace for dangerous sinks into Quickfix, jump through hits with `]q`/`[q`, tag real findings with `VULN:` / `AUDIT:` / `SINK:`, and review all tagged spots via `<leader>st`.

### Case 6 — Fast Directory Refactors & Safe Rollback
1. Press `-` to open the current directory in `oil.nvim`, rename/create files like text lines, and save with `:w`.
2. Press `<leader>U` to inspect and jump across undo branches with `undotree`.

---

## 9. Keymap Reference, Healthcheck & Sources

### 9.1 Quick Keymap Summary (`<leader>` = `<Space>`)

| Group | Keymaps | Purpose |
| --- | --- | --- |
| **Editing & Clipboard** | `Ctrl+A`, `Ctrl+C` (Visual), `<leader>ya`, `<leader>p` | Select all, copy to Windows/system clipboard, copy whole file, safe paste |
| **Cmdline Completion** | `↓`/`↑` or `Tab`/`Shift+Tab`, then `Enter` | Scroll `:` command suggestions and execute immediately |
| **Files & Search** | `<leader><space>`, `<leader>sg`, `<leader>e`, `-` | Find files, live grep, sidebar explorer, Oil buffer |
| **Harpoon** | `<leader>ha`, `<leader>hm`, `<leader>h1`–`4` | Pin and jump across active files |
| **LSP & Diagnostics** | `gd`, `gr`, `K`, `<leader>ca`, `<leader>cr`, `<leader>xx` | Definitions, refs, hover, actions, rename, Trouble |
| **Debug & Tasks** | `<leader>db`, `<leader>dc`, `<leader>dO`, `<leader>di`, `<leader>du`, `<leader>ow` | Breakpoints, continue, step, DAP UI, Overseer |
| **Git & Diff** | `<leader>gg`, `<leader>gv`, `<leader>gH` | LazyGit, Diffview, file commit history |
| **Security & HTTP** | `<leader>Sx`, `<leader>Sh`, `<leader>Sn`, `<leader>Si`, `<leader>Ss`, `<leader>Sg`, `<leader>Sj`, `<leader>Se`/`d`, `<leader>Su`/`U`, `<leader>Sa`, `<leader>st`, `<leader>Rs` | Hex, Hash, Entropy, BinInfo, Strings, Sink scan, JWT, Base64, URL codec, ASan build, Audit tags, HTTP run |
| **Antigravity AI** | `<leader>ac`, `<leader>aa`, `<leader>ai`, `<leader>aA` | Toggle AI Chat, Action Palette, Inline Edit, Add selection to Chat |
| **History** | `<leader>U` | Undotree |

### 9.2 Verification & Troubleshooting
- Run `:LazyHealth` and `:checkhealth` after first launch.
- Run `:Mason` to verify `clangd`, `codelldb`, `basedpyright`, `ruff`, `debugpy`, and `vtsls` installed cleanly.
- If `:HexToggle` errors, install `xxd` (`sudo apt install xxd` on Ubuntu/Debian/WSL).

### 9.3 References & Sources Synthesized
- [LazyVim Official Documentation](https://www.lazyvim.org/) — core architecture, extras, `snacks.nvim`, and `blink.cmp`.
- [devas.life — Effective Neovim setup for agentic coding towards 2027](https://www.devas.life/effective-neovim-setup-for-agentic-coding-towards-2027/) — numbered handbook documentation structure and lean workflow philosophy.
- [folke/snacks.nvim](https://github.com/folke/snacks.nvim), [Saghen/blink.cmp](https://github.com/Saghen/blink.cmp), & [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim).
- [stevearc/oil.nvim](https://github.com/stevearc/oil.nvim), [ThePrimeagen/harpoon](https://github.com/ThePrimeagen/harpoon) (v2), & [mbbill/undotree](https://github.com/mbbill/undotree).
- [mfussenegger/nvim-dap](https://github.com/mfussenegger/nvim-dap), [stevearc/overseer.nvim](https://github.com/stevearc/overseer.nvim), [RaafatTurki/hex.nvim](https://github.com/RaafatTurki/hex.nvim), [mistweaverco/kulala.nvim](https://github.com/mistweaverco/kulala.nvim), & [sindrets/diffview.nvim](https://github.com/sindrets/diffview.nvim).
