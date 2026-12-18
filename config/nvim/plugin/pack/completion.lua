vim.pack.add({
  "https://github.com/rafamadriz/friendly-snippets",
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
})

require("blink.cmp").setup({
  keymap = { preset = "default" },
  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 250 },
    list = { selection = { preselect = true, auto_insert = false } },
  },
  sources = {
    default = { "lazydev", "lsp", "path", "snippets", "buffer" },
    providers = {
      lazydev = {
        name = "LazyDev",
        module = "lazydev.integrations.blink",
        score_offset = 100,
      },
      lsp = {
        -- Drop non-member globals/tilde items tsc mixes into member completion after `.`
        transform_items = function(ctx, items)
          local before_keyword = ctx.line:sub(1, ctx.bounds.start_col - 1)
          if before_keyword:sub(-1) ~= "." then
            return items
          end
          return vim.tbl_filter(function(item)
            return item.sortText ~= "15" and not vim.startswith(item.label, "~")
          end, items)
        end,
      },
    },
  },
  fuzzy = {
    implementation = "prefer_rust_with_warning",
    sorts = { "score", "kind", "sort_text" },
  },
  signature = { enabled = true },
  cmdline = {
    enabled = true,
    keymap = { preset = "inherit" },
    completion = {
      menu = { auto_show = true },
      ghost_text = { enabled = false },
    },
  },
})
