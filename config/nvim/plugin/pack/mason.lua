vim.pack.add({
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/mason-org/mason-lspconfig.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
})

---@type { lsp?: string[], tools?: string[] }[]
local packages = {
  -- Systems
  { lsp = { "clangd" }, tools = { "clang-format" } },
  { lsp = { "gopls" }, tools = { "golangci-lint" } },
  { lsp = { "rust_analyzer" } },

  -- Scripting
  { lsp = { "lua_ls" }, tools = { "stylua" } },
  { lsp = { "ty", "ruff" } },
  { lsp = { "bashls" }, tools = { "shellcheck", "shfmt" } },

  -- Web
  { lsp = { "html" }, tools = { "htmlhint" } },
  { lsp = { "cssls" }, tools = { "stylelint" } },
  { lsp = { "tsc", "svelte", "oxlint" }, tools = { "eslint_d", "prettierd" } },
  { lsp = { "elmls" }, tools = { "elm-format" } },

  -- Data & Docs
  { lsp = { "jsonls" } },
  { lsp = { "yamlls" }, tools = { "yamllint" } },
  { lsp = { "tombi" } },
  { lsp = { "lemminx" }, tools = { "xmlformatter" } },
  { lsp = { "marksman" } },
}

local lsp, ensure_installed = {}, {}
for _, entry in ipairs(packages) do
  vim.list_extend(lsp, entry.lsp or {})
  vim.list_extend(ensure_installed, entry.lsp or {})
  vim.list_extend(ensure_installed, entry.tools or {})
end

require("mason").setup()
require("mason-lspconfig").setup({ automatic_enable = lsp })
require("mason-tool-installer").setup({
  ensure_installed = ensure_installed,
  auto_update = true,
  debounce_hours = 24,
})
