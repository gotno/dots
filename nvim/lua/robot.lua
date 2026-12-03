vim.pack.add({
  'https://github.com/folke/sidekick.nvim',
})
require('sidekick').setup({
    nes = {
    ---@type boolean|fun(buf:integer):boolean?
    enabled = function()
      return vim.g.sidekick_nes ~= false and vim.b.sidekick_nes ~= false
    end,
    debounce = 100,
    trigger = {
      -- events that trigger sidekick next edit suggestions
      events = { "ModeChanged i:n", "TextChanged", "User SidekickNesDone" },
    },
    clear = {
      -- events that clear the current next edit suggestion
      events = { "TextChangedI", "InsertEnter" },
      esc = true, -- clear next edit suggestions when pressing <Esc>
    },
    ---@class sidekick.diff.Opts
    ---@field inline? "words"|"chars"|false Enable inline diffs
    ---@field show? "always"|"cursor" `cursor` will only show the diff when the cursor is at the edit position.
    diff = {
      inline = false,
      show = "always",
    },
    signs = true, -- show signs for next edit suggestions
    jumplist = true, -- add an entry to the jumplist
  },
  cli = {
    mux = {
      enabled = true,
      backend = 'tmux',
    },
    win = {
      layout = 'right',
      split = {
        width = 80,
      },
    },
    tools = {
      copilot = {
        cmd = {
          'copilot',
          '--banner',
          '--allow-tool=shell(date:*)',
          '--allow-tool=shell(echo:*)',
          '--allow-tool=shell(cat:*)',
          '--allow-tool=shell(ls:*)',
          '--allow-tool=shell(mkdir:*)',
          '--allow-tool=shell(wc:*)',
          '--allow-tool=shell(head:*)',
          '--allow-tool=shell(tail:*)',
          '--allow-tool=shell(sort:*)',
          '--allow-tool=shell(grep:*)',
          '--allow-tool=shell(tr:*)',
          '--allow-tool=shell(printf:*)',
          '--allow-tool=shell(find:*)',
          '--allow-tool=shell(git add:*)',
          '--allow-tool=shell(git commit:*)',
          '--allow-tool=shell(git status:*)',
          '--allow-tool=shell(git log:*)',
          '--allow-tool=shell(git diff:*)',
          '--allow-tool=shell(git tag:*)',
        },
      },
    },
  },
})

vim.keymap.set(
  {'n', 'x'},
  ',c',
  function()
    require("sidekick.cli").toggle({ name = "claude", focus = true })
  end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  {'n', 'x'},
  ',>',
  function()
    require("sidekick.cli").select({ filter = { installed = true } })
  end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  {'n', 'x'},
  ',.',
  function()
    require("sidekick.cli").toggle({ name = "copilot", focus = true })
  end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  {'n', 'x'},
  ',t',
  function()
    require("sidekick.cli").send({ msg = "{this}" })
  end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  {'x'},
  ',v',
  function()
    require("sidekick.cli").send({ msg = "{selection}" })
  end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  {'n'},
  ',f',
  function()
    require("sidekick.cli").send({ msg = "{file}" })
  end,
  { noremap = true, silent = true }
)

vim.keymap.set(
  {'i'},
  '<tab>',
  function()
    -- jump to or apply next edit
    if require('sidekick').nes_jump_or_apply() then
      return
    end

    -- trigger inline completion if present
    if vim.lsp.inline_completion.get() then
      return
    end

    -- otherwise, fall back to default <tab>
    return '<tab>'
  end,
  { noremap = true, silent = true }
)

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local bufnr = args.buf
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    local client_has_inline_completion =
      client:supports_method(
        vim.lsp.protocol.Methods.textDocument_inlineCompletion,
        bufnr
      )

    if client_has_inline_completion then
      vim.lsp.inline_completion.enable(true, { bufnr = bufnr })
    end
  end
})
