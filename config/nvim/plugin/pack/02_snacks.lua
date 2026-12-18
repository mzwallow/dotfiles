vim.pack.add({ "https://github.com/folke/snacks.nvim" })

require("snacks").setup({
  bigfile = { enabled = true }, -- Disable heavy features on >1.5MB / long-line files
  quickfile = { enabled = true }, -- Render file early when opening directly from CLI
  input = { enabled = true }, -- Floating vim.ui.input prompt
  picker = { enabled = true }, -- Fuzzy finder + vim.ui.select replacement
  indent = { enabled = true }, -- Indent guides and active scope line
  notifier = { enabled = true }, -- Floating vim.notify toasts + history
  image = { enabled = true }, -- Inline image/PDF/math/mermaid rendering in Ghostty
  words = { enabled = true }, -- Auto-highlight LSP references and jump with ]]/[[
  statuscolumn = { enabled = true }, -- Gutter signs, folds, and line numbers
})

local map = vim.keymap.set
local function pick(lhs, source, desc, opts, mode)
  map(mode or "n", lhs, function()
    Snacks.picker[source](opts)
  end, { desc = desc })
end

-- Find
pick("<leader>ff", "files", "Find files")
pick("<leader>fs", "smart", "Smart find files")
pick("<leader>fb", "buffers", "Buffers")
pick("<leader>fr", "recent", "Recent files")
pick("<leader>fc", "files", "Find config file", { cwd = vim.fn.stdpath("config") })

-- Search
pick("<leader>/", "grep", "Grep")
pick("<leader>sw", "grep_word", "Grep word or selection", nil, { "n", "x" })
pick("<leader>sb", "lines", "Buffer lines")
pick("<leader>sd", "diagnostics", "Diagnostics")
pick("<leader>sh", "help", "Help pages")
pick("<leader>sk", "keymaps", "Keymaps")
pick("<leader>sn", "notifications", "Notification history")
pick("<leader>sr", "resume", "Resume last picker")

-- Git & GitHub
pick("<leader>gs", "git_status", "Git status")
pick("<leader>gd", "git_diff", "Git diff hunks")
pick("<leader>gl", "git_log", "Git log")
pick("<leader>gi", "gh_issue", "GitHub issues")
pick("<leader>gp", "gh_pr", "GitHub PRs")
map("n", "<leader>gb", function()
  Snacks.git.blame_line()
end, { desc = "Git blame line" })
map({ "n", "x" }, "<leader>gB", function()
  Snacks.gitbrowse()
end, { desc = "Git browse" })
map("n", "<leader>gg", function()
  Snacks.lazygit()
end, { desc = "Lazygit" })

-- Buffers
map("n", "<leader>bd", function()
  Snacks.bufdelete()
end, { desc = "Delete buffer" })
map("n", "<leader>bo", function()
  Snacks.bufdelete.other()
end, { desc = "Delete other buffers" })

-- UI / Zen / Scratch
map("n", "<leader>z", function()
  Snacks.zen()
end, { desc = "Toggle zen mode" })
map("n", "<leader>Z", function()
  Snacks.zen.zoom()
end, { desc = "Toggle split zoom" })
map("n", "<leader>.", function()
  Snacks.scratch()
end, { desc = "Toggle scratch buffer" })
map("n", "<leader>S", function()
  Snacks.scratch.select()
end, { desc = "Select scratch buffer" })
map("n", "<leader>un", function()
  Snacks.notifier.hide()
end, { desc = "Dismiss notifications" })
map("n", "]]", function()
  Snacks.words.jump(vim.v.count1)
end, { desc = "Next LSP reference" })
map("n", "[[", function()
  Snacks.words.jump(-vim.v.count1)
end, { desc = "Prev LSP reference" })

-- Toggles (integrated with which-key icons)
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.words():map("<leader>uW")
