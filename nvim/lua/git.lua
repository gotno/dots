vim.pack.add({
  'https://github.com/lewis6991/gitsigns.nvim',
})
require('gitsigns').setup({
  signs = {
    add          = { text = '' },
    change       = { text = '' },
    delete       = { text = '_', show_count = true },
    topdelete    = { text = '‾', show_count = true },
    changedelete = { text = '~', show_count = true },
    untracked    = { text = '┆' },
  },

  signs_staged = {
    add          = { text = '┃' },
    change       = { text = '┃' },
    delete       = { text = '_' },
    topdelete    = { text = '‾' },
    changedelete = { text = '~' },
    untracked    = { text = '┆' },
  },
  on_attach = function(bufnr)
    local gitsigns = require "gitsigns"

    local function map(mode, key, fn, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(
        mode,
        key,
        function()
          fn()
          vim.defer_fn(
            function()
              gitsigns.reset_base()
            end,
            100
          )
        end,
        opts
      )
    end

    -- jump to next/prev hunk
    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gitsigns.nav_hunk 'next'
      end
    end)
    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gitsigns.nav_hunk 'prev'
      end
    end)

    -- stage/unstage hunk visual/normal
    map('v', '<leader>gsh', function()
      gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end)
    map('n', '<leader>gsh', gitsigns.stage_hunk)

    -- reset hunk visual/normal
    map('v', '<leader>grh', function()
      gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end)
    map('n', '<leader>grh', gitsigns.reset_hunk)

    -- diff hunk
    map('n', '<leader>gdh', gitsigns.preview_hunk_inline)
    map('n', '<leader>gdH', gitsigns.preview_hunk)

    -- blame
    map('n', '<leader>gbl', gitsigns.blame_line)
    map('n', '<leader>gbt', gitsigns.toggle_current_line_blame)
    map('n', '<leader>gbb', gitsigns.blame)
  end
})

vim.pack.add({
  'https://github.com/neogitorg/neogit',
})

vim.pack.add({
  'https://github.com/sindrets/diffview.nvim',
})
require('diffview').setup({
  view = {
    default = {
      disable_diagnostics = true,
    },
    file_history = {
      disable_diagnostics = true,
    },
  },
  keymaps = {
    view = {
      {
        'n', 'gF',
        require('diffview.actions').goto_file_edit,
        { desc = 'Open the file in the previous tabpage' },
      },
      {
        'n', 'gf',
        require('diffview.actions').goto_file_split,
        { desc = 'Open the file in a new split' },
      },
    },
  },
})
vim.keymap.set('n', '<leader>do', '<cmd>DiffviewOpen<cr>')
vim.keymap.set('n', '<leader>dc', '<cmd>DiffviewClose<cr>')

vim.pack.add({ "https://github.com/smnatale/remark.nvim" })
require("remark").setup({
  open = "vsplit",
  snippets = true,
  signs = true,
  sign_text = "",
  virtual_text = true,
  github = {
    mode = 'run', -- run or copy, run creates the pending review w/o copy-pasting
    open = true, -- w/ run, open the PR in the browser to submit the review
  },
})
vim.keymap.set({ "n", "x" }, "<leader>rc", "<cmd>RemarkComment<cr>")
vim.keymap.set("n", "<leader>rf", "<cmd>RemarkComment!<cr>")
vim.keymap.set("n", "<leader>re", "<cmd>RemarkEdit<cr>")
vim.keymap.set("n", "<leader>rx", "<cmd>RemarkDelete<cr>")
vim.keymap.set("n", "<leader>rd", "<cmd>RemarkDone<cr>")
vim.keymap.set("n", "<leader>rv", "<cmd>RemarkView<cr>")
