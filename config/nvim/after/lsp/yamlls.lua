---@type vim.lsp.Config
return {
  before_init = function(_, config)
    config.settings.yaml.schemas =
      vim.tbl_extend("force", config.settings.yaml.schemas or {}, require("schemastore").yaml.schemas())
  end,
  settings = {
    yaml = {
      schemaStore = {
        -- Disable built-in schemaStore to use schemastore.nvim instead
        enable = false,
        -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
        url = "",
      },
    },
  },
}
