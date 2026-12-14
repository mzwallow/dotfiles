vim.opt.shortmess:append("c")

---@module "lazy"
---@type LazySpec
return {
  { -- optional blink completion source for require statements and module annotations
    "saghen/blink.cmp",
    version = "1.*",
    -- optional: provides snippets for the snippet source
    dependencies = {
      "rafamadriz/friendly-snippets",
      {
        "bydlw98/blink-cmp-sshconfig",
        build = "make",
      },
    },
    opts_extend = { "sources.default" },
    ---@module "blink-cmp"
    ---@type blink.cmp.Config
    opts = {
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 250 },
        list = { selection = { preselect = true, auto_insert = false } },
      },
      sources = {
        -- add lazydev to your completion providers
        default = {
          "lazydev",
          "lsp",
          "path",
          "snippets",
          "buffer",
          "sshconfig",
        },
        providers = {
          lazydev = {
            name = "LazyDev",
            module = "lazydev.integrations.blink",
            -- make lazydev completions top priority (see `:h blink.cmp`)
            score_offset = 100,
          },
          -- Drop non-member items tsc mixes into member completion after a `.`
          -- (globals at sortText "15", ~-labels), keeping real type members first.
          lsp = {
            transform_items = function(ctx, items)
              local before_keyword = ctx.line:sub(1, ctx.bounds.start_col - 1)
              if before_keyword:sub(-1) ~= '.' then return items end
              return vim.tbl_filter(function(item)
                return item.sortText ~= '15' and not vim.startswith(item.label, '~')
              end, items)
            end,
          },
          sshconfig = {
            name = "SshConfig",
            module = "blink-cmp-sshconfig",
          },
        },
      },
      fuzzy = {
        implementation = "prefer_rust_with_warning",
        sorts = { 'score', 'kind', 'sort_text' },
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
      keymap = {
        preset = "default",
      },
    },
  },
  {
    "folke/lazydev.nvim",
    ft = "lua", -- only load on lua files
    ---@module "lazydev"
    ---@type lazydev.Config
    opts = {
      library = {
        -- See the configuration section for more details
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },
}
