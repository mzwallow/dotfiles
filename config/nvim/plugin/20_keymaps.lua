local map = vim.keymap.set

map("n", "<leader><leader>", "<cmd>source %<CR>", { desc = "Source current file" })
map("n", "<leader>x", ":.lua<CR>", { desc = "Execute current Lua line" })
map("x", "<leader>x", ":lua<CR>", { desc = "Execute selected Lua" })

map("x", ">", ">gv", { desc = "Indent selection" })
map("x", "<", "<gv", { desc = "Outdent selection" })
-- Return "<Ignore>" at BOF/EOF: "" drops Visual mode and falls through to built-in K
map("x", "J", function()
  if math.max(vim.fn.line("v"), vim.fn.line(".")) >= vim.fn.line("$") then
    return "<Ignore>"
  end
  return ":m '>+1<CR>gv=gv"
end, { expr = true, silent = true, desc = "Move selection down" })
map("x", "K", function()
  if math.min(vim.fn.line("v"), vim.fn.line(".")) <= 1 then
    return "<Ignore>"
  end
  return ":m '<-2<CR>gv=gv"
end, { expr = true, silent = true, desc = "Move selection up" })

map("x", "<leader>p", "p", { desc = "Paste and yank replaced text" })
map("x", "p", "P", { desc = "Paste without overwriting register" })
map("n", "<esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
