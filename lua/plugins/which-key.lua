return {
  'folke/which-key.nvim',
  event = 'VimEnter',
  opts = {
    -- delay between pressing a key and opening which-key (milliseconds)
    delay = 0,
    icons = { mappings = vim.g.have_nerd_font },

    -- Document existing key chains
    spec = {
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>g', group = '[G]it Hunk', mode = { 'n', 'v' } },
      { '<leader>c', group = '[C]olor', mode = { 'n', 'v' } },
      { '<leader>L', group = '[L]ive Share' },
    },
  },
}
