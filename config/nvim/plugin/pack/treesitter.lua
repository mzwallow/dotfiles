-- Neovim 0.13 built-in Treesitter features (no plugin required):
--   Node selection (Visual): an / in (parent / child), ]n / [n (next / prev sibling), ]N / [N (extend)
--   Inspection:              :Inspect (captures under cursor / Visual range), :InspectTree (live AST)
--   Commenting:              gc{motion}, gcc, {Visual}gc, gc textobject (dgc, gcgc)
--
-- Note: `PackChanged` hook in `plugin/30_autocmds.lua` runs `:TSUpdate` when `nvim-treesitter` updates.
vim.pack.add({
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },
  "https://github.com/nvim-treesitter/nvim-treesitter-context",
  "https://github.com/windwp/nvim-ts-autotag",
})

-- Sticky header showing outer scope (function/class/block) at top of window
require("treesitter-context").setup({
  enable = true,
  multiwindow = true,
  max_lines = 3,
})

-- Auto-close and auto-rename HTML/Svelte/TSX/XML tags
require("nvim-ts-autotag").setup()

-- Structural textobjects, motions, and parameter swapping
require("nvim-treesitter-textobjects").setup({
  select = { lookahead = true },
  move = { set_jumps = true },
})

-- Select textobjects (x = Visual, o = Operator-pending; avoids shadowing Select mode)
local select_textobject = require("nvim-treesitter-textobjects.select").select_textobject
for lhs, spec in pairs({
  af = { "@function.outer", "Select around function" },
  ["if"] = { "@function.inner", "Select inner function" },
  ac = { "@class.outer", "Select around class" },
  ic = { "@class.inner", "Select inner class" },
  aa = { "@parameter.outer", "Select around parameter" },
  ia = { "@parameter.inner", "Select inner parameter" },
}) do
  vim.keymap.set({ "x", "o" }, lhs, function()
    select_textobject(spec[1], "textobjects")
  end, { desc = spec[2] })
end

-- Jump to function/class boundaries (keeps built-in `[a`/`]a` arglist mappings intact)
local move = require("nvim-treesitter-textobjects.move")
for lhs, spec in pairs({
  ["]f"] = { move.goto_next_start, "@function.outer", "Next function start" },
  ["[f"] = { move.goto_previous_start, "@function.outer", "Previous function start" },
  ["]F"] = { move.goto_next_end, "@function.outer", "Next function end" },
  ["[F"] = { move.goto_previous_end, "@function.outer", "Previous function end" },
  ["]c"] = { move.goto_next_start, "@class.outer", "Next class start" },
  ["[c"] = { move.goto_previous_start, "@class.outer", "Previous class start" },
  ["]C"] = { move.goto_next_end, "@class.outer", "Next class end" },
  ["[C"] = { move.goto_previous_end, "@class.outer", "Previous class end" },
}) do
  vim.keymap.set({ "n", "x", "o" }, lhs, function()
    if vim.wo.diff and (lhs == "]c" or lhs == "[c") then
      vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
      return
    end
    spec[1](spec[2], "textobjects")
  end, { desc = spec[3] })
end

-- Swap adjacent parameters
local swap = require("nvim-treesitter-textobjects.swap")
vim.keymap.set("n", "<leader>a", function()
  swap.swap_next("@parameter.inner")
end, { desc = "Swap with next parameter" })
vim.keymap.set("n", "<leader>A", function()
  swap.swap_previous("@parameter.inner")
end, { desc = "Swap with previous parameter" })

-- Keep folds open by default; cap automatic fold nesting depth
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldnestmax = 3

local ts = require("nvim-treesitter")
local installing = {}

-- Enable native highlighting, window-local folding, and (when supported) indentation
local function enable_treesitter(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  if not pcall(vim.treesitter.start, buf, lang) then
    return
  end
  if vim.treesitter.query.get(lang, "folds") then
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
      vim.wo[win][0].foldmethod = "expr"
      vim.wo[win][0].foldexpr = vim.treesitter.foldexpr
    end
  end
  -- Only override indentexpr when nvim-treesitter provides an indents query for `lang`
  if vim.treesitter.query.get(lang, "indents") then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

vim.api.nvim_create_autocmd("FileType", {
  desc = "Enable treesitter highlighting, folding, and indentation",
  group = vim.api.nvim_create_augroup("treesitter-setup", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang then
      return
    end

    if vim.treesitter.language.add(lang) then
      enable_treesitter(ev.buf, lang)
      return
    end

    -- Auto-install missing available parsers asynchronously on first FileType hit
    if installing[lang] then
      table.insert(installing[lang], ev.buf)
      return
    end
    if not vim.tbl_contains(ts.get_available(), lang) then
      return
    end

    installing[lang] = { ev.buf }
    ts.install({ lang }):await(function(err)
      local pending = installing[lang]
      installing[lang] = nil
      if err then
        return
      end
      vim.schedule(function()
        for _, buf in ipairs(pending) do
          enable_treesitter(buf, lang)
        end
      end)
    end)
  end,
})
