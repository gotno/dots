vim.pack.add({
  'https://github.com/akinsho/toggleterm.nvim',
})

require('toggleterm').setup({
  open_mapping = '<c-t>',
})

vim.keymap.set('t', '<c-r>', function()
  local register = vim.fn.getcharstr()
  return '<C-\\><C-N>"'..register..'pi'
end, { expr = true })

local Terminal  = require('toggleterm.terminal').Terminal

-- width of a sidekick_terminal window in the current tab, or 0 if none
local function sidekick_width()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == 'sidekick_terminal' then
      return vim.api.nvim_win_get_width(win) + 1
    end
  end
  return 0
end

local lazygit_theme_path = vim.fn.tempname() .. '.yml'
local lazygit_theme = {
  activeBorderColor = { fg = 'MatchParen', bold = true },
  cherryPickedCommitBgColor = { fg = 'Identifier' },
  cherryPickedCommitFgColor = { fg = 'Function' },
  defaultFgColor = { fg = 'Normal' },
  inactiveBorderColor = { fg = 'FloatBorder' },
  optionsTextColor = { fg = 'Function' },
  searchingActiveBorderColor = { fg = 'MatchParen', bold = true },
  selectedLineBgColor = { bg = 'Visual' },
  unstagedChangesColor = { fg = 'DiagnosticError' },
}

local function update_lazygit_theme()
  local lines = { 'gui:', '  theme:' }
  for key, spec in pairs(lazygit_theme) do
    local attr = spec.fg and 'fg' or 'bg'
    local hl = vim.api.nvim_get_hl(0, {
      name = spec.fg or spec.bg,
      link = false,
      create = false,
    })
    if hl[attr] then
      local colors = { string.format('#%06x', hl[attr]) }
      if spec.bold then table.insert(colors, 'bold') end
      table.insert(lines, '    ' .. key .. ': ' .. vim.json.encode(colors))
    end
  end
  local delta = 'delta --' .. vim.o.background .. ' --paging=never --line-numbers'
  vim.list_extend(lines, {
    'git:',
    '  diffRenderers:',
    '    - command: ' .. vim.json.encode(delta),
  })
  vim.fn.writefile(lines, lazygit_theme_path)
end

-- lazygit writes its current repo dir here on quit, used for on_exit below
local lazygit_new_dir_file = vim.fn.tempname()
local lazygit_env = { LAZYGIT_NEW_DIR_FILE = lazygit_new_dir_file }

local lazygit = Terminal:new({
  cmd = function()
    update_lazygit_theme()

    if not lazygit_env.LG_CONFIG_FILE then
      local config_files = vim.env.LG_CONFIG_FILE or ''
      if config_files == '' then
        local result = vim.system({ 'lazygit', '-cd' }, { text = true }):wait()
        if result.code ~= 0 then
          error('Failed to find LazyGit config directory: ' .. vim.trim(result.stderr))
        end
        local config_path = vim.fs.joinpath(vim.trim(result.stdout), 'config.yml')
        if vim.fn.filereadable(config_path) == 1 then
          config_files = config_path
        end
      end
      lazygit_env.LG_CONFIG_FILE = config_files == '' and lazygit_theme_path
        or config_files .. ',' .. lazygit_theme_path
    end
    return 'lazygit'
  end,

  env = lazygit_env,

  on_open = function(term)
    -- LazyGit reloads changed config files when it receives focus.
    vim.api.nvim_chan_send(term.job_id, '\27[I')
  end,

  -- follow lazygit to a new worktree/repo when it quits
  on_exit = function(term)
    local ok, lines = pcall(vim.fn.readfile, lazygit_new_dir_file)
    os.remove(lazygit_new_dir_file)
    local new_dir = ok and lines[1] and vim.trim(lines[1]) or ''
    if new_dir == '' or vim.fn.isdirectory(new_dir) == 0 then return end
    -- toggleterm caches the resolved dir, so point the next open here
    term.dir = new_dir
    if vim.fs.normalize(new_dir) ~= vim.fs.normalize(vim.fn.getcwd(-1, -1)) then
      vim.schedule(function()
        -- leave terminal mode first: session restore runs :normal, which fails in it
        if vim.api.nvim_get_mode().mode == 't' then
          vim.api.nvim_feedkeys(vim.keycode('<C-\\><C-n>'), 'nx', false)
        end
        vim.api.nvim_set_current_dir(new_dir)
        vim.notify('cwd: ' .. new_dir)
      end)
    end
  end,

  hidden = true,
  dir = 'git_dir',
  direction = 'float',
  float_opts = {
    border = 'rounded',
    -- leave room for sidekick if it is open
    width = function() return vim.o.columns - sidekick_width() - 6 end,
    height = vim.o.lines - 4,
    row = 1,
    col = 2,
  },
})

vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('LazygitTheme', { clear = true }),
  callback = function()
    if lazygit_env.LG_CONFIG_FILE then
      update_lazygit_theme()
      if lazygit:is_open() then
        vim.api.nvim_chan_send(lazygit.job_id, '\27[I')
      end
    end
  end,
})

vim.keymap.set(
  {'n', 'x'},
  ',,',
  function()
    lazygit:toggle()
    vim.schedule(function() vim.cmd('startinsert') end)
  end,
  { noremap = true, silent = true }
)

local lazydocker = Terminal:new({
  cmd = 'lazydocker',
  hidden = true,
  dir = 'git_dir',
  direction = 'float',
  float_opts = {
    border = 'rounded',
  },
})
vim.keymap.set(
  {'n', 'x'},
  ',d',
  function()
    lazydocker:toggle()
    vim.schedule(function() vim.cmd('startinsert') end)
  end,
  { noremap = true, silent = true }
)

local btop = Terminal:new({
  cmd = 'btop',
  hidden = true,
  dir = 'git_dir',
  direction = 'float',
  float_opts = {
    border = 'rounded',
  },
})
vim.keymap.set(
  {'n', 'x'},
  ',b',
  function()
    btop:toggle()
    vim.schedule(function() vim.cmd('startinsert') end)
  end,
  { noremap = true, silent = true }
)

vim.api.nvim_create_autocmd({ 'TermOpen' }, {
  callback = function()

    local is_lazygit =
      string.find(vim.api.nvim_buf_get_name(0), 'lazygit') ~= nil
    local is_lazydocker =
      string.find(vim.api.nvim_buf_get_name(0), 'lazydocker') ~= nil
    local is_btop =
      string.find(vim.api.nvim_buf_get_name(0), 'btop') ~= nil
    local is_robot =
      string.find(vim.bo.filetype, 'sidekick_terminal') ~= nil
      -- when cli.mux.enabled, the buffer's name is blank
      -- string.find(vim.api.nvim_buf_get_name(0), 'copilot') ~= nil

    -- toggle lazygit from within lazygit
    if is_lazygit then
      vim.keymap.set(
        't',
        ',,', function() lazygit:toggle() end,
        { buffer = true, noremap = true, silent = true }
      )
    end

    -- toggle lazydocker from within lazydocker
    if is_lazydocker then
      vim.keymap.set(
        't',
        ',d', function() lazydocker:toggle() end,
        { buffer = true, noremap = true, silent = true }
      )
    end

    -- toggle btop from within btop
    if is_btop then
      vim.keymap.set(
        't',
        ',b', function() btop:toggle() end,
        { buffer = true, noremap = true, silent = true }
      )
    end

    -- remap esc unless we're in a tui that wants control of esc
    if not is_lazygit and not is_lazydocker and not is_btop and not is_robot then
      vim.keymap.set('t', '<esc>', '<c-\\><c-n>', { buffer = true })
    end

    -- fake mouse/pgup/pgdown scrolling for robots
    local send_pg_up = function()
      vim.api.nvim_chan_send(vim.bo.channel, "\27[5~")
    end
    local send_scroll_up = function()
      vim.api.nvim_chan_send(vim.bo.channel, "\27[<64;1;1M")
    end
    local send_pg_down = function()
      vim.api.nvim_chan_send(vim.bo.channel, "\27[6~")
    end
    local send_scroll_down = function()
      vim.api.nvim_chan_send(vim.bo.channel, "\27[<65;1;1M")
    end

    if is_robot then
      vim.keymap.set('t', '<c-k>', send_scroll_up, { buffer = true })
      vim.keymap.set('t', '<c-j>', send_scroll_down, { buffer = true })
      vim.keymap.set('t', '<c-u>', send_pg_up, { buffer = true })
      vim.keymap.set('t', '<c-d>', send_pg_down, { buffer = true })
      -- navigate rightward to exit insert mode
      vim.keymap.set(
        't', '<c-l>', '<c-\\><c-n>',
        { buffer = true, noremap = true }
      )
    end

    -- tmux nav h/l
    -- in a terminal, exit insert mode first
    if not is_robot then
      vim.keymap.set(
        't', '<c-h>', '<c-\\><c-n><cmd>TmuxNavigateLeft<cr>',
        { buffer = true }
      )
      vim.keymap.set(
        't', '<c-l>', '<c-\\><c-n><cmd>TmuxNavigateRight<cr>',
        { buffer = true }
      )
    end

    -- tmux nav j/k
    -- lazygit uses ctrl-j/k to reorder commits
    if not is_lazygit and not is_robot then
      vim.keymap.set(
        't', '<c-j>', '<c-\\><c-n><cmd>TmuxNavigateDown<cr>',
        { buffer = true }
      )
      vim.keymap.set(
        't', '<c-k>', '<c-\\><c-n><cmd>TmuxNavigateUp<cr>',
        { buffer = true }
      )
    end
  end,
})

-- heredoc swap
-- local yml = [=[
-- theme:
--   foo: $blah
--   blah: $nonk
-- ]=]
-- print((yml:gsub(
--   '$(%w+)', {
--     blah = 'werp',
--     nonk = 'foo',
--   }))
-- )

-- lazygit config spec
-- https://github.com/jesseduffield/lazygit/blob/master/docs/Config.md

-- snacks lazygit theme override
-- ---@class snacks.lazygit
-- ---@overload fun(opts?: snacks.lazygit.Config): snacks.win
-- local M = setmetatable({}, {
--   __call = function(t, ...)
--     return t.open(...)
--   end,
-- })
--
-- M.meta = {
--   desc = "Open LazyGit in a float, auto-configure colorscheme and integration with Neovim",
-- }
--
-- ---@alias snacks.lazygit.Color {fg?:string, bg?:string, bold?:boolean}
--
-- ---@class snacks.lazygit.Theme: table<number, snacks.lazygit.Color>
-- ---@field activeBorderColor snacks.lazygit.Color
-- ---@field cherryPickedCommitBgColor snacks.lazygit.Color
-- ---@field cherryPickedCommitFgColor snacks.lazygit.Color
-- ---@field defaultFgColor snacks.lazygit.Color
-- ---@field inactiveBorderColor snacks.lazygit.Color
-- ---@field optionsTextColor snacks.lazygit.Color
-- ---@field searchingActiveBorderColor snacks.lazygit.Color
-- ---@field selectedLineBgColor snacks.lazygit.Color
-- ---@field unstagedChangesColor snacks.lazygit.Color
--
-- ---@class snacks.lazygit.Config: snacks.terminal.Opts
-- ---@field args? string[]
-- ---@field theme? snacks.lazygit.Theme
-- local defaults = {
--   -- automatically configure lazygit to use the current colorscheme
--   -- and integrate edit with the current neovim instance
--   configure = true,
--   -- extra configuration for lazygit that will be merged with the default
--   -- snacks does NOT have a full yaml parser, so if you need `"test"` to appear with the quotes
--   -- you need to double quote it: `"\"test\""`
--   config = {
--     os = { editPreset = "nvim-remote" },
--     gui = {
--       -- set to an empty string "" to disable icons
--       nerdFontsVersion = "3",
--     },
--   },
--   theme_path = svim.fs.normalize(vim.fn.stdpath("cache") .. "/lazygit-theme.yml"),
--   -- Theme for lazygit
--   -- stylua: ignore
--   theme = {
--     [241]                      = { fg = "Special" },
--     activeBorderColor          = { fg = "MatchParen", bold = true },
--     cherryPickedCommitBgColor  = { fg = "Identifier" },
--     cherryPickedCommitFgColor  = { fg = "Function" },
--     defaultFgColor             = { fg = "Normal" },
--     inactiveBorderColor        = { fg = "FloatBorder" },
--     optionsTextColor           = { fg = "Function" },
--     searchingActiveBorderColor = { fg = "MatchParen", bold = true },
--     selectedLineBgColor        = { bg = "Visual" }, -- set to `default` to have no background colour
--     unstagedChangesColor       = { fg = "DiagnosticError" },
--   },
--   win = {
--     style = "lazygit",
--   },
-- }
--
-- Snacks.config.style("lazygit", {})
--
-- -- re-create config file on startup
-- local dirty = true
-- local config_dir ---@type string?
--
-- -- re-create theme file on ColorScheme change
-- vim.api.nvim_create_autocmd("ColorScheme", {
--   callback = function()
--     dirty = true
--   end,
-- })
--
-- ---@param opts snacks.lazygit.Config
-- local function env(opts)
--   if not config_dir then
--     local out = vim.fn.system({ "lazygit", "-cd" })
--     local lines = vim.split(out, "\n", { plain = true })
--
--     if vim.v.shell_error == 0 and #lines > 1 then
--       config_dir = vim.split(lines[1], "\n", { plain = true })[1]
--
--       ---@type string[]
--       local config_files = vim.tbl_filter(function(v)
--         return v:match("%S")
--       end, vim.split(vim.env.LG_CONFIG_FILE or "", ",", { plain = true }))
--
--       -- add the default config file if it exists and is not already there
--       if #config_files == 0 then
--         local default_config = svim.fs.normalize(config_dir .. "/config.yml")
--         if vim.loop.fs_stat(default_config) then
--           config_files[1] = default_config
--         end
--       end
--
--       -- add the theme file if it's not already there
--       if not vim.tbl_contains(config_files, opts.theme_path) then
--         table.insert(config_files, opts.theme_path)
--       end
--
--       vim.env.LG_CONFIG_FILE = table.concat(config_files, ",")
--     else
--       local msg = {
--         "Failed to get **lazygit** config directory.",
--         "Will not apply **lazygit** config.",
--         "",
--         "# Error:",
--         vim.trim(out),
--       }
--       Snacks.notify.error(msg, { title = "lazygit" })
--     end
--   end
-- end
--
-- ---@param v snacks.lazygit.Color
-- ---@return string[]
-- local function get_color(v)
--   ---@type string[]
--   local color = {}
--   for _, c in ipairs({ "fg", "bg" }) do
--     if v[c] then
--       local name = v[c]
--       local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
--       local hl_color ---@type number?
--       if c == "fg" then
--         hl_color = hl and hl.fg or hl.foreground
--       else
--         hl_color = hl and hl.bg or hl.background
--       end
--       if hl_color then
--         table.insert(color, string.format("#%06x", hl_color))
--       end
--     end
--   end
--   if v.bold then
--     table.insert(color, "bold")
--   end
--   return color
-- end
--
-- ---@param opts snacks.lazygit.Config
-- local function update_config(opts)
--   ---@type table<string, string[]>
--   local theme = {}
--
--   for k, v in pairs(opts.theme) do
--     if type(k) == "number" then
--       local color = get_color(v)
--       -- LazyGit uses color 241 a lot, so also set it to a nice color
--       -- pcall, since some terminals don't like this
--       pcall(io.write, ("\27]4;%d;%s\7"):format(k, color[1]))
--     else
--       theme[k] = get_color(v)
--     end
--   end
--
--   local config = vim.tbl_deep_extend("force", { gui = { theme = theme } }, opts.config or {})
--
--   local function yaml_val(val)
--     if type(val) == "boolean" then
--       return tostring(val)
--     end
--     return type(val) == "string" and not val:find("^\"'`") and ("%q"):format(val) or val
--   end
--
--   local function to_yaml(tbl, indent)
--     indent = indent or 0
--     local lines = {}
--     for k, v in pairs(tbl) do
--       table.insert(lines, string.rep(" ", indent) .. k .. (type(v) == "table" and ":" or ": " .. yaml_val(v)))
--       if type(v) == "table" then
--         if (vim.islist or vim.tbl_islist)(v) then
--           for _, item in ipairs(v) do
--             table.insert(lines, string.rep(" ", indent + 2) .. "- " .. yaml_val(item))
--           end
--         else
--           vim.list_extend(lines, to_yaml(v, indent + 2))
--         end
--       end
--     end
--     return lines
--   end
--   vim.fn.writefile(to_yaml(config), opts.theme_path)
--   dirty = false
-- end
--
-- -- Opens lazygit, properly configured to use the current colorscheme
-- -- and integrate with the current neovim instance
-- ---@param opts? snacks.lazygit.Config
-- function M.open(opts)
--   ---@type snacks.lazygit.Config
--   opts = Snacks.config.get("lazygit", defaults, opts)
--
--   local cmd = { "lazygit" }
--   vim.list_extend(cmd, opts.args or {})
--
--   if opts.configure then
--     if dirty then
--       update_config(opts)
--     end
--     env(opts)
--   end
--
--   return Snacks.terminal(cmd, opts)
-- end
--
-- -- Opens lazygit with the log view
-- ---@param opts? snacks.lazygit.Config
-- function M.log(opts)
--   opts = opts or {}
--   opts.args = opts.args or { "log" }
--   return M.open(opts)
-- end
--
-- -- Opens lazygit with the log of the current file
-- ---@param opts? snacks.lazygit.Config|{}
-- function M.log_file(opts)
--   local file = vim.trim(vim.api.nvim_buf_get_name(0))
--   opts = opts or {}
--   opts.args = vim.list_extend(opts.args or {}, { "-f", file })
--   opts.cwd = vim.fn.fnamemodify(file, ":h")
--   return M.open(opts)
-- end
--
-- ---@private
-- function M.health()
--   local ok = vim.fn.executable("lazygit") == 1
--   Snacks.health[ok and "ok" or "error"](("{lazygit} %sinstalled"):format(ok and "" or "not "))
-- end
--
-- return M
