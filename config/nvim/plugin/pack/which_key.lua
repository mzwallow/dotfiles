vim.pack.add({ "https://github.com/folke/which-key.nvim" })

require("which-key").setup({
  preset = "helix",
  delay = 350,
  spec = {
    { "<leader>f", group = "Find" },
    { "<leader>s", group = "Search" },
    { "<leader>c", group = "Code", mode = { "n", "x" } },
    { "<leader>g", group = "Git" },
    { "<leader>h", group = "Hunks", mode = { "n", "x" } },
    { "<leader>b", group = "Buffers" },
    { "<leader>u", group = "UI / Toggle" },
  },
})

vim.keymap.set("n", "<leader>?", function()
  require("which-key").show({ global = false })
end, { desc = "Buffer local keymaps" })
