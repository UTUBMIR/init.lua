return {
  {
    'nvim-neotest/neotest',
    ft = { 'zig', 'cs' },

    dependencies = {
      'Issafalcon/neotest-dotnet',
      'lawrence-laz/neotest-zig',
    },

    config = function()
      local neotest = require 'neotest'

      neotest.setup {
        adapters = {
          require 'neotest-dotnet' {
            test_run_strategy = 'dap',
          },

          require 'neotest-zig' {
            dap = {
              adapter = 'lldb',
            },
          },
        },
      }

      vim.api.nvim_create_autocmd('FileType', {
        pattern = { 'cs', 'zig' },
        callback = function()
          local opts = { noremap = true, silent = true, buffer = true }

          vim.keymap.set(
            'n',
            '<leader>r',
            function() require('neotest').run.run() end,
            vim.tbl_extend('force', opts, { desc = '[R]un test/class under cursor' })
          )

          vim.keymap.set(
            'n',
            '<leader>F',
            function() require('neotest').run.run(vim.fn.expand '%') end,
            vim.tbl_extend('force', opts, { desc = 'Run all tests in current [F]ile' })
          )

          vim.keymap.set('n', '<leader>A', function() neotest.run.run(vim.fn.expand '%:p:h') end, vim.tbl_extend('force', opts, { desc = 'Run all tests' }))

          vim.keymap.set(
            'n',
            '<leader>ts',
            function() require('neotest').summary.toggle() end,
            vim.tbl_extend('force', opts, { desc = 'Show [T]est [S]ummary' })
          )
        end,
      })
    end,
  },
}
