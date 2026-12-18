---@type vim.lsp.Config
return {
  settings = {
    xml = {
      catalogs = { vim.fn.stdpath("config") .. "/after/lsp/catalog.xml" },
    },
  },
}
