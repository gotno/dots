-- leader
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.g.have_nerd_font = true

-- g< to show spill ([+n] indicator)
require('vim._core.ui2').enable({})

vim.o.cmdheight = 0
vim.pack.add({
  'https://github.com/rachartier/tiny-cmdline.nvim',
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

-- cleanup:
-- :lua =vim.pack.del(vim.iter(vim.pack.get()):filter(function(x) return not x.active end):map(function(x) return x.spec.name end):totable())
