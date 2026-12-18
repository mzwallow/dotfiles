---@type vim.lsp.Config
return {
  settings = {
    -- Leave `enable_build_on_save` unset so ZLS auto-enables build-on-save
    -- via the `check` step in build.zig; `false` would hard-disable it.
    build_on_save_args = { "-fincremental" },
  },
}
