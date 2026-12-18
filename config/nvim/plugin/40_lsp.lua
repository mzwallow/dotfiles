vim.diagnostic.config({
  severity_sort = true,
  virtual_lines = { current_line = true },
})

-- Neovim 0.13 built-in LSP defaults kept intact:
--   grn (rename), gra (code action), grx (codelens), gO (outline),
--   K (hover), i_<C-s> (signature help), [d/]d & <C-w>d (diagnostics)
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Attach LSP Snacks picker keymaps",
  group = vim.api.nvim_create_augroup("lsp-keymaps", { clear = true }),
  callback = function(ev)
    local function pick(lhs, source, desc, extra)
      local opts = vim.tbl_extend("force", { buffer = ev.buf, desc = desc }, extra or {})
      vim.keymap.set("n", lhs, function()
        Snacks.picker[source]()
      end, opts)
    end

    pick("gd", "lsp_definitions", "Goto definition")
    pick("gD", "lsp_declarations", "Goto declaration")
    pick("grr", "lsp_references", "References", { nowait = true })
    pick("gri", "lsp_implementations", "Implementations")
    pick("grt", "lsp_type_definitions", "Type definition")
    pick("gai", "lsp_incoming_calls", "Incoming calls")
    pick("gao", "lsp_outgoing_calls", "Outgoing calls")
    pick("<leader>ss", "lsp_symbols", "Document symbols")
    pick("<leader>sS", "lsp_workspace_symbols", "Workspace symbols")
  end,
})
