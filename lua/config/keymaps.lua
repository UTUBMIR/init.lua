vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

vim.keymap.set('n', '<leader>ds', function()
  -- 1. Grab the filetype of your working file before shifting focus
  local current_ft = vim.bo.filetype

  -- 2. Open a vertical split on the left with a clean scratch buffer
  vim.cmd 'leftabove vnew'
  vim.opt_local.buftype = 'nofile'
  vim.opt_local.bufhidden = 'wipe'

  -- 3. Match the filetype so Treesitter knows what it is looking at
  vim.bo.filetype = current_ft

  -- 4. Read the saved file contents and delete the leftover blank line
  vim.cmd 'r #'
  vim.cmd '1d'
  vim.cmd 'diffthis'

  -- 5. Map 'q' to close the scratch buffer, and turn off diff mode on exit
  vim.keymap.set('n', 'q', '<cmd>diffoff! | q<CR>', { buffer = true, silent = true })

  -- 6. Return to your working buffer and enable diff mode there too
  vim.cmd 'wincmd p'
  vim.cmd 'diffthis'
end, { desc = '[D]iff buffer to [S]aved' })

vim.api.nvim_create_user_command('Do', function(opts)
  local keys = vim.api.nvim_replace_termcodes(opts.args, true, false, true)
  vim.api.nvim_feedkeys(keys, 'x', false)
  -- vim.cmd("redraw")
end, { nargs = 1 })

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

local warnings_visible = true

vim.keymap.set('n', '<leader>tw', function()
  warnings_visible = not warnings_visible
  if warnings_visible then
    vim.diagnostic.config {
      virtual_text = true,
    }
    print 'Warnings shown'
  else
    vim.diagnostic.config {
      virtual_text = false,
    }
    print 'Warnings hidden'
  end
end, { desc = 'Toggle LSP Warnings' })

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- Toggle whether snippets are included in automatic completion results.
vim.api.nvim_create_user_command('ToggleAutoSnippets', function()
  vim.g.auto_snippets = not vim.g.auto_snippets
  vim.notify('Auto snippets: ' .. (vim.g.auto_snippets and 'ON' or 'OFF'))
end, { desc = 'Toggle automatic snippet completion source' })
