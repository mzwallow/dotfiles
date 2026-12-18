vim.pack.add({ "https://github.com/mfussenegger/nvim-lint" })

local lint = require("lint")

-- Remaining non-LSP linters (ruff, oxlint, tombi, bashls/shellcheck, zls lint via LSP)
lint.linters_by_ft = {
  go = { "golangcilint" },
  html = { "htmlhint" },
  css = { "stylelint" },
  scss = { "stylelint" },
  less = { "stylelint" },
  yaml = { "yamllint" },
}

local eslint_fts = {
  javascript = true,
  typescript = true,
  javascriptreact = true,
  typescriptreact = true,
  svelte = true,
}

local eslint_configs = {
  "eslint.config.js",
  "eslint.config.mjs",
  "eslint.config.cjs",
  "eslint.config.ts",
  "eslint.config.mts",
  "eslint.config.cts",
  ".eslintrc",
  ".eslintrc.js",
  ".eslintrc.cjs",
  ".eslintrc.json",
  ".eslintrc.yml",
  ".eslintrc.yaml",
}

local function has_eslint_config(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    return false
  end
  return vim.fs.find(eslint_configs, { path = vim.fs.dirname(name), upward = true })[1] ~= nil
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
  desc = "Run non-LSP linters",
  group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" or not vim.bo[ev.buf].modifiable or vim.bo[ev.buf].filetype == "bigfile" then
      return
    end
    lint.try_lint()
    if eslint_fts[vim.bo[ev.buf].filetype] and has_eslint_config(ev.buf) then
      lint.try_lint("eslint_d")
    end
  end,
})
