-- Highlight when yanking text (see `:help vim.hl.hl_op()`)
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking text",
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Run plugin build/update hooks before the first `vim.pack.add()` in `plugin/pack/*.lua`.
-- Match `ev.data.spec.name` (PackChanged's pattern is the full plugin path, not its name),
-- and run `:TSUpdate` on `update` only so initial installs don't trigger a full rebuild.
vim.api.nvim_create_autocmd("PackChanged", {
  desc = "Run plugin build/update hooks",
  group = vim.api.nvim_create_augroup("pack-hooks", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

-- Persist ./Session.vim for tmux-resurrect (`:Session` starts, `:Session!` stops)
vim.api.nvim_create_user_command("Session", function(opts)
  if opts.bang then
    vim.fn.delete("Session.vim")
  else
    vim.cmd.mksession({ "Session.vim", bang = true })
  end
end, { bang = true, desc = "Create or remove ./Session.vim for tmux-resurrect" })

vim.api.nvim_create_autocmd("VimLeavePre", {
  desc = "Update ./Session.vim on exit if session tracking is active",
  group = vim.api.nvim_create_augroup("session-persist", { clear = true }),
  callback = function()
    if vim.uv.fs_stat("Session.vim") then
      vim.cmd.mksession({ "Session.vim", bang = true })
    end
  end,
})
