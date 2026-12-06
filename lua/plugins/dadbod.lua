return {
  'joryeugene/dadbod-grip.nvim',
  dependencies = { 'tpope/vim-dadbod' },
  cmd = { 'Grip', 'GripConnect' },
  keys = {
    { '<leader>db', '<cmd>GripConnect<cr>', desc = 'Database Grid (Grip)' },
  },
}
