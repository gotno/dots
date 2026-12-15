-- leader
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.g.have_nerd_font = true

-- g< to show spill ([+n] indicator)
require('vim._core.ui2').enable({})

vim.o.cmdheight = 0
vim.o.showcmdloc = 'statusline'
vim.pack.add({
  'https://github.com/rachartier/tiny-cmdline.nvim',
})
require('tiny-cmdline').setup({
  native_types = {},
})

require 'options'
require 'keymaps'
require 'autocmds'
require 'lsp'

require 'color'
require 'git'
require 'markdown'
require 'mini'
require 'robot'
require 'session'
require 'statusline'
require 'tabline'
require 'terminal'
require 'nav'
require 'treesitter'
require 'util'

-- where does this go?
vim.pack.add({
  'https://github.com/grohith327/nvim-scratchpad',
})
require('nvim-scratchpad').setup({})

-- `:packupdate` to update to latest version
-- `:packupdate ++lockfile` to update to lockfile versions
-- `:packdel ++all` to delete all inactive plugins.
