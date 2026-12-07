vim.pack.add({
  'https://github.com/christoomey/vim-tmux-navigator',
})

vim.g.tmux_navigator_no_mappings = 1

vim.keymap.set({ 'n', 'v' }, '<c-h>', '<cmd>TmuxNavigateLeft<cr>')
vim.keymap.set({ 'n', 'v' }, '<c-j>', '<cmd>TmuxNavigateDown<cr>')
vim.keymap.set({ 'n', 'v' }, '<c-k>', '<cmd>TmuxNavigateUp<cr>')
vim.keymap.set({ 'n', 'v' }, '<c-l>', '<cmd>TmuxNavigateRight<cr>')
vim.keymap.set({ 'n', 'v' }, '<c-\\>', '<cmd>TmuxNavigatePrevious<cr>')
-- see terminal.lua for in-terminal mappings

-- bafa for buffer management
vim.pack.add({
  {
    src = 'https://github.com/dont-be-evil-company/bafa.nvim.git',
    version = 'v2.0.0',
  }
})
require('bafa').setup({
  ui = {
    position = { preset = 'center' },
  },
})
vim.keymap.set(
  {'n', 'x'}, ';',
  function() require('bafa').toggle() end,
  { noremap = true, silent = true }
)

-- winshift for moving windows around
vim.pack.add({
  'https://github.com/sindrets/winshift.nvim'
})
require('winshift').setup({})

-- briefly change background color to highlight the moved window
local flash = function(cmd)
  local init_bg = vim.api.nvim_get_hl(0, { name = 'Normal', link = false }).bg
  local hi = vim.api.nvim_get_hl(0, { name = 'Visual', link = false }).bg
  vim.api.nvim_set_hl(0, 'normal', { bg = hi })
  vim.cmd(cmd)
  vim.defer_fn(
    function()
      vim.api.nvim_set_hl(0, 'normal', { bg = init_bg })
    end,
    80
  )
end
vim.keymap.set('n', '<leader><C-h>', function() flash('WinShift left') end)
vim.keymap.set('n', '<leader><C-j>', function() flash('WinShift down') end)
vim.keymap.set('n', '<leader><C-k>', function() flash('WinShift up') end)
vim.keymap.set('n', '<leader><C-l>', function() flash('WinShift right') end)
