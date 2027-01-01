-- mini.files: file explorer (Miller columns) installed via `vim.pack`.
--   Directories are shown as editable buffers: edit the listing like text
--   (rename lines, dd, yy/p, add lines) and press `=` to apply the changes.
--   Icons come from mini.icons (set up in plugins/mini-pick.lua).
--   See `:help mini.files`.

vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.files' },
}, { confirm = false })

local files = require 'mini.files'

files.setup {
  windows = {
    -- Show a preview of the entry under the cursor (file contents / dir listing).
    preview = true,
    width_preview = 50,
  },
  mappings = {
    -- `l` enters a directory, or opens a file AND closes the explorer
    -- (the default `L` behavior). The plain "open file, keep tree open"
    -- action is unmapped. `L` is set below (same as `l` + trim left).
    go_in = '',
    go_in_plus = 'l',
  },
}

-- `L`: like `l`, then drop the columns left of the focused one (mirror of `H`,
-- which goes out and trims right). Opening a file closes the explorer, in
-- which case trim_left is a no-op.
vim.api.nvim_create_autocmd('User', {
  group = vim.api.nvim_create_augroup('my-mini-files', { clear = true }),
  pattern = 'MiniFilesBufferCreate',
  callback = function(args)
    -- <CR>: same as `l` (enter directory / open file and close explorer).
    vim.keymap.set('n', '<CR>', function()
      for _ = 1, vim.v.count1 do
        files.go_in { close_on_file = true }
      end
    end, { buffer = args.data.buf_id, nowait = true, desc = 'Go in entry plus (like l)' })

    vim.keymap.set('n', 'L', function()
      for _ = 1, vim.v.count1 do
        files.go_in { close_on_file = true }
      end
      files.trim_left()
    end, { buffer = args.data.buf_id, nowait = true, desc = 'Go in entry + trim left' })

    -- <C-s>: apply pending edits (same as `=`), mirroring the global "save"
    -- mapping, which can't work here (`:w` fails: these buffers have buftype set).
    -- In insert mode, leave insert first, like the global <C-s> does.
    vim.keymap.set('n', '<C-s>', files.synchronize, { buffer = args.data.buf_id, desc = 'Apply file system edits' })
    vim.keymap.set('i', '<C-s>', '<Esc><Cmd>lua MiniFiles.synchronize()<CR>', { buffer = args.data.buf_id, desc = 'Apply file system edits' })
  end,
})

-- Open at the current file (revealing it in its directory); fall back to cwd
-- for buffers without a real file (e.g. the start screen, terminals).
vim.keymap.set('n', '<leader>&', function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' or not vim.uv.fs_stat(path) then
    path = nil
  end
  files.open(path)
end, { desc = 'File tree (mini.files)' })
