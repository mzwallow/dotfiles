vim.pack.add({ "https://github.com/stevearc/oil.nvim" })

local detail = false

require("oil").setup({
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
  constrain_cursor = "name",
  watch_for_changes = true,
  lsp_file_methods = {
    autosave_changes = "unmodified",
  },
  view_options = { show_hidden = true },
  keymaps = {
    ["<C-j>"] = { "actions.preview_scroll_down", mode = "n" },
    ["<C-k>"] = { "actions.preview_scroll_up", mode = "n" },
    ["yp"] = { "actions.yank_entry", mode = "n" },
    ["<leader>y"] = { "actions.copy_to_system_clipboard", mode = { "n", "x" } },
    ["<leader>P"] = { "actions.paste_from_system_clipboard", mode = "n" },
    ["<leader>t"] = { "actions.open_terminal", mode = "n" },
    ["<leader>:"] = { "actions.open_cmdline", opts = { shorten_path = true }, mode = "n" },
    ["<leader>q"] = { "actions.send_to_qflist", mode = "n" },
    ["gd"] = {
      desc = "Toggle file detail view",
      callback = function()
        detail = not detail
        if detail then
          require("oil").set_columns({ "icon", "permissions", "size", "mtime" })
        else
          require("oil").set_columns({ "icon" })
        end
      end,
    },
  },
})

vim.keymap.set("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })
