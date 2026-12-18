vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

require("conform").setup({
  formatters_by_ft = {
    -- Systems
    c = { "clang-format" },
    cpp = { "clang-format" },
    go = { "golangci-lint", timeout_ms = 1500 },
    rust = { "rustfmt" },
    zig = { "zigfmt" },

    -- Scripting
    lua = { "stylua" },
    python = { "ruff_format" },
    sh = { "shfmt" },
    bash = { "shfmt" },

    -- Web
    html = { "prettierd" },
    css = { "prettierd" },
    scss = { "prettierd" },
    javascript = { "prettierd" },
    typescript = { "prettierd" },
    javascriptreact = { "prettierd" },
    typescriptreact = { "prettierd" },
    svelte = { "prettierd" },
    elm = { "elm_format" },

    -- Data
    json = { "prettierd" },
    jsonc = { "prettierd" },
    yaml = { "prettierd" },
    toml = { "tombi" },
    xml = { "xmlformatter" },

    -- Fallback for filetypes without a dedicated formatter
    ["_"] = { "trim_whitespace" },
  },
  default_format_opts = {
    lsp_format = "fallback",
    timeout_ms = 500,
  },
  format_on_save = function(buf)
    if
      vim.g.autoformat == false
      or vim.b[buf].autoformat == false
      or vim.bo[buf].filetype == "bigfile"
      or vim.bo[buf].buftype ~= ""
    then
      return nil
    end
    return {}
  end,
  log_level = vim.log.levels.ERROR,
  notify_on_error = true,
  notify_no_formatters = false,
})

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  require("conform").format({ async = true })
end, { desc = "Format buffer" })

Snacks.toggle({
  id = "autoformat",
  name = "Auto Format",
  get = function()
    return vim.g.autoformat ~= false
  end,
  set = function(state)
    vim.g.autoformat = state
  end,
}):map("<leader>uf")
