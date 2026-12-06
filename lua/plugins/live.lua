return {
  'azratul/live-share.nvim',
  dependencies = { 'vhyrro/luarocks.nvim' },
  config = function()
    require('live-share').setup {
      transport = 'ws',
      service = 'nokey@localhost.run', -- or "ngrok", "serveo.net", "nokey@localhost.run"
      username = 'UTUBMIR',
      openssl_lib = 'libcrypto-4-x64.dll',
    }

    vim.keymap.set('n', '<leader>Lh', '<cmd>LiveShareHostStart<CR>', { desc = '[L]ive share [H]ost session' })
    vim.keymap.set('n', '<leader>Lj', function()
      vim.ui.input({ prompt = 'Session URL: ' }, function(url)
        if url and url ~= '' then vim.cmd('LiveShareJoin ' .. url) end
      end)
    end, { desc = '[L]ive share [J]oin session' })
    vim.keymap.set('n', '<leader>Ls', '<cmd>LiveShareStop<CR>', { desc = '[L]ive share [S]top session' })
    vim.keymap.set('n', '<leader>Lp', '<cmd>LiveSharePeers<CR>', { desc = '[L]ive share [P]eers' })
    vim.keymap.set('n', '<leader>Lf', '<cmd>LiveShareFollow<CR>', { desc = '[L]ive share [F]ollow peer' })
    vim.keymap.set('n', '<leader>Lu', '<cmd>LiveShareUnfollow<CR>', { desc = '[L]ive share [U]nfollow peer' })
    vim.keymap.set('n', '<leader>Lw', '<cmd>LiveShareWorkspace<CR>', { desc = '[L]ive share [W]orkspace browser' })
    vim.keymap.set('n', '<leader>Lt', '<cmd>LiveShareTerminal<CR>', { desc = '[L]ive share [T]erminal' })
  end,
}
