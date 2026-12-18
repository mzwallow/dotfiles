vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

require("gitsigns").setup({
  on_attach = function(buf)
    local gs = require("gitsigns")
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    -- Hunk navigation (`]h`/`[h` keeps Treesitter's `]c`/`[c` class jumps untouched)
    map("n", "]h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, "Next hunk")
    map("n", "[h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, "Previous hunk")

    -- Actions
    map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
    map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
    map("x", "<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage hunk")
    map("x", "<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset hunk")
    map("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
    map("n", "<leader>hR", gs.reset_buffer, "Reset buffer")
    map("n", "<leader>hp", gs.preview_hunk_inline, "Preview hunk inline")
    map("n", "<leader>hd", gs.diffthis, "Diff against index")
    map("n", "<leader>hD", function()
      gs.diffthis("~")
    end, "Diff against last commit")

    -- Toggles
    map("n", "<leader>ub", gs.toggle_current_line_blame, "Toggle line blame")
    map("n", "<leader>uG", gs.toggle_word_diff, "Toggle word diff")

    -- Text object
    map({ "o", "x" }, "ih", gs.select_hunk, "Select hunk")
  end,
})
