vim.pack.add({ "https://github.com/folke/flash.nvim" })

require("flash").setup({})

local flash_maps = {
  { { "n", "x", "o" }, "s", "jump", "Flash" },
  { { "n", "x", "o" }, "S", "treesitter", "Flash treesitter" },
  { "o", "r", "remote", "Remote flash" },
  { { "o", "x" }, "R", "treesitter_search", "Treesitter search" },
  { "c", "<C-s>", "toggle", "Toggle flash search" },
}

for _, spec in ipairs(flash_maps) do
  vim.keymap.set(spec[1], spec[2], function()
    require("flash")[spec[3]]()
  end, { desc = spec[4] })
end
