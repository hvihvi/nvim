vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Rank insert-mode completion candidates by fuzzy match quality.
vim.opt.completeopt = { 'menuone', 'noselect', 'popup', 'fuzzy' }

vim.opt.number = true

vim.opt.mouse = 'a'

vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time
-- Displays which-key popup sooner
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true


-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 999

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>') -- overriden by multicursor

-- Save current buffer with Ctrl+s
vim.keymap.set('n', '<C-s>', ':w<CR>', { noremap = true, silent = true })
vim.keymap.set('i', '<C-s>', '<Esc>:w<CR>', { noremap = true, silent = true })

-- save all changed files when pressing ZZ
vim.api.nvim_set_keymap('n', 'ZZ', ':wqa<CR>', { noremap = true, silent = true })


-- Remap x  and c to use the black hole register by default
vim.api.nvim_set_keymap('n', 'x', '"_x', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', 'c', '"_c', { noremap = true, silent = true })
vim.api.nvim_set_keymap('v', 'c', '"_c', { noremap = true, silent = true })

-- move selection up of down
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv")
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv")


-- Up/Down/Next centered
vim.keymap.set('n', '<C-d>', '<C-d>zz')
vim.keymap.set('n', '<C-u>', '<C-u>zz')
vim.keymap.set('n', 'n', 'nzzzv')
vim.keymap.set('n', 'N', 'Nzzzv')

-- prevent from accidentally pressing <C-z> and suspending neovim
vim.keymap.set({ '', 'n', 'i' }, '<C-z>', '<Nop>', { noremap = true, silent = true })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd('FocusLost', {
  group = vim.api.nvim_create_augroup('FocusLostStuff', { clear = true }),
  callback = function()
    vim.cmd.stopinsert()
    vim.cmd.wall { mods = { silent = true } }
  end,
})

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- [[ Plugins ]]
--    Managed by Neovim's built-in plugin manager, `vim.pack` (Neovim 0.12+).
--    See `:help vim.pack`.
--
--    Each module under `lua/plugins/` calls `vim.pack.add{...}` to install its
--    plugin(s) and then configures them. Adding a plugin = create a module and
--    require it here. The lockfile lives at `nvim-pack-lock.json` (committed).
require 'plugins.tokyonight'
require 'plugins.mini-pick'
require 'plugins.mini-files'
require 'plugins.treesitter'
require 'plugins.mini-clue'
require 'plugins.git'

-- [[ LSP ]]
--    Native LSP client configuration (Neovim 0.11+). See lua/lsp.lua.
require 'lsp'

-- [[ Godot external editor ]]
--    When launched inside a Godot project, listen on `<project>/server.pipe`
--    so the Godot editor opens files in this running nvim instance (instead of
--    spawning a new one per file). Godot's "Exec Flags" must point at the same
--    pipe (see README). Harmless outside Godot projects.
local godot_root = vim.fs.root(vim.uv.cwd() or '.', 'project.godot')
if godot_root then
  local pipe = godot_root .. '/server.pipe'
  if not vim.uv.fs_stat(pipe) then
    vim.fn.serverstart(pipe)
  end
end
