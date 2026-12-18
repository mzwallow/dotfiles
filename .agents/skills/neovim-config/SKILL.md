---
name: neovim-config
description: >-
  Architecture, Neovim 0.13 / vim.pack invariants, and headless verification
  workflow for dotfiles/config/nvim. Use when adding plugins, editing core
  options/keymaps/autocmds, or debugging Neovim 0.13 configuration in dotfiles.
---

# Neovim 0.13 Config (`dotfiles/config/nvim`)

## Layout & Conventions

- Active config: `config/nvim/` (`~/.config/nvim -> ~/dotfiles/config/nvim`).
  Leave `config/nvim.new/` untouched as legacy reference.
- `init.lua`: minimal bootstrap only (`vim.loader.enable()`, `mapleader`,
  `maplocalleader`) so leaders exist before `plugin/` files auto-source.
- `plugin/10_options.lua`, `20_keymaps.lua`, `30_autocmds.lua` (includes `:Session` /
  `VimLeavePre` `:mksession!` for `tmux-resurrect`), `40_lsp.lua`: ordered core
  config (ASCII sort: `0-9` runs before `plugin/pack/`).
- `plugin/pack/{00_colorscheme,01_icons,02_snacks}.lua`: numbered prefixes
  ensure colorscheme, `mini.icons`, and `_G.Snacks` load before consumers.
- `plugin/pack/builtin.lua`: Neovim 0.13 built-in `:packadd` modules
  (`nvim.undotree`, `nvim.difftool`, `cfilter`).
- `plugin/pack/<name>.lua`: co-located per-plugin `vim.pack.add()` + setup +
  keymaps. Commit `config/nvim/nvim-pack-lock.json` and `config/nvim/stylua.toml`.
- `after/ftplugin/` and `after/lsp/`: filetype and native `vim.lsp.config`
  overrides.

## Verified Neovim 0.13 & `vim.pack` Invariants

1. **`PackChanged` hooks go in `plugin/30_autocmds.lua`** (before the first
   `vim.pack.add()` call). `PackChanged`'s `pattern` is the **full plugin
   path**, not the plugin name — match `ev.data.spec.name` inside the
   callback, and call `vim.cmd.packadd(name)` if `not ev.data.active`.
2. **Check installed plugin source after `vim.pack.add()`** before writing
   setup code (web summaries often mix legacy `master` and rewritten `main`
   APIs, e.g. `nvim-treesitter` / `nvim-treesitter-textobjects`).
3. **Check 0.13 built-ins before adding plugins or autocmds:**
   - `vim.hl.hl_op()` (replaces deprecated `vim.hl.on_yank()`)
   - OS-filewatcher `autoread` (no `FocusGained` `checktime` autocmd needed)
   - Built-in `gc`/`gcc` with `LanguageTree` injections & `bo.commentstring`
   - Built-in Visual `P` (preserves `+`/unnamed registers without `@0` hacks)
   - Built-in Visual node selection (`an`/`in`/`]n`/`[n`/`]N`/`[N`)
   - Built-in `:w ++p` / `:wall ++p` (parent directory creation)
   - `vim.o` table assignments & Lua functions on `expr` options
     (`vim.wo[win][0].foldexpr = vim.treesitter.foldexpr`)
4. **API & keymap gotchas:**
   - `vim.treesitter.language.add(lang)` returns `(nil, err)` rather than
     throwing — do not wrap in `pcall` to test parser existence.
   - Gate `foldexpr`/`indentexpr` on
     `vim.treesitter.query.get(lang, "folds" | "indents")`.
   - Use `"x"` (not `"v"`) for Visual maps so Select mode (`s`) stays clean.
   - Visual `expr = true` no-ops must return `"<Ignore>"`, not `""` (`""`
     drops Visual mode and can fall through to built-ins like `v_K`).
   - Preserve built-in `[a`/`]a` arglist maps and fall back to built-in
     diff-hunk `]c`/`[c` when `vim.wo.diff` is true.
   - Load `schemastore.nvim` inside `before_init` in
     `after/lsp/{jsonls,yamlls}.lua` (top-level `require` loads ~840KB eagerly
     at startup).
   - Include `{ path = "snacks.nvim", words = { "Snacks" } }` in
     `lazydev.library` so files using `_G.Snacks` without `require("snacks")`
     get `0` `lua_ls` warnings.
   - Pin `blink.cmp` via `version = vim.version.range("1.*")` for prebuilt Rust
     fuzzy binaries; omit manual `vim.lsp.config("*", ...)` (`blink-cmp.lua`
     already registers capabilities on 0.11+).
   - Set `vim.g.nvim_surround_no_visual_mappings = true` *before* `vim.pack.add`
     for `nvim-surround` v4 so Visual `S` stays on `flash.nvim` (map Visual
     surround to `gs`/`gS`).
   - Keep `<C-w>h/j/k/l` (no `<C-h/j/k/l>` remaps so 0.13 `<C-l>`
     multicursor-clear stays intact) and `]h`/`[h` for `gitsigns` (preserves
     Treesitter `]c`/`[c`).

## Verification

Run headless Neovim against `~/.config/nvim` (requires `BypassSandbox: true`
when accessing `~/.config/nvim`, `~/.local/share/nvim`, or GitHub):

1. Test real user actions with `nvim_feedkeys(..., "tx", false)` (Insert-mode
   typing, Visual selection/paste, boundary BOF/EOF, diff splits, non-TS
   buffers like `oil` or `:help`), not just `package.loaded`.
2. Trigger `VimEnter`/`UIEnter` explicitly via `nvim_exec_autocmds` when
   testing deferred UI hooks headlessly, and exit blocking `getcharstr()` loops
   (`which-key.show`, `flash.treesitter`) via `vim.defer_fn` `<Esc>`.
3. Verify `stylua --config-path config/nvim/stylua.toml --check config/nvim/`
   passes, `lua_ls` reports `0` diagnostics across config Lua files, exit code
   is `0`, and `config/nvim/nvim-pack-lock.json` is updated after any
   `vim.pack.add()` / `vim.pack.del()` change.
