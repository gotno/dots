vim.pack.add({
  'https://github.com/rmagatti/auto-session',
})
require('auto-session').setup({
  git_use_branch_name = true,
  git_auto_restore_on_branch_change = false,

  -- save the old session and load the new one on :cd (e.g. after lazygit quits)
  cwd_change_handling = true,

  -- keep terminals (sidekick, toggleterm) when a session restore wipes buffers
  preserve_buffer_on_restore = function(buf)
    return vim.bo[buf].buftype == 'terminal'
  end,

  -- detach sidekick CLIs before leaving a dir (tmux keeps them running)
  pre_cwd_changed_cmds = {
    function()
      for _, term in pairs(require('sidekick.cli.terminal').terminals) do
        term:close()
      end
    end,
  },

  -- reattach a sidekick CLI already running (in tmux) for the new dir
  post_cwd_changed_cmds = {
    function()
      local filter = { cwd = true, started = true, external = false }
      if #require('sidekick.cli.state').get(filter) > 0 then
        require('sidekick.cli').show({ filter = filter, focus = false })
      end
    end,
  },

  no_restore_cmds = {
    -- no session for the new dir: start clean (startup is handled separately)
    function(is_startup)
      if is_startup then return end

      vim.cmd('silent! tabonly | silent! only')

      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buf].buftype == '' and not vim.bo[buf].modified then
          pcall(vim.api.nvim_buf_delete, buf, {})
        end
      end
    end,
  },
})

vim.keymap.set(
  {'n', 'x'},
  '<leader>r/', '<cmd>AutoSession search<cr>',
  { noremap = false, silent = false }
)
vim.keymap.set(
  {'n', 'x'},
  '<leader>rs', '<cmd>AutoSession save<cr>',
  { noremap = false, silent = false }
)
vim.keymap.set(
  {'n', 'x'},
  '<leader>rr', '<cmd>AutoSession restore<cr>',
  { noremap = false, silent = false }
)
vim.keymap.set(
  {'n', 'x'},
  '<leader>rt', '<cmd>AutoSession toggle<cr>',
  { noremap = false, silent = false }
)
