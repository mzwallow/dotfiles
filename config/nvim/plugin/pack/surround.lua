-- Set before vim.pack.add so plugin/nvim-surround.lua leaves Visual `S` for flash.nvim
vim.g.nvim_surround_no_visual_mappings = true

vim.pack.add({ "https://github.com/kylechui/nvim-surround" })

require("nvim-surround").setup({})

vim.keymap.set("x", "gs", "<Plug>(nvim-surround-visual)", { desc = "Add a surrounding pair around visual selection" })
vim.keymap.set(
  "x",
  "gS",
  "<Plug>(nvim-surround-visual-line)",
  { desc = "Add a surrounding pair around visual selection, on new lines" }
)
