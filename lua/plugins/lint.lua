return {
  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPre', 'BufNewFile' },

    config = function()
      local lint = require 'lint'

      -- Python-powered Zig linter
      lint.linters.zig = {
        name = 'zig',
        cmd = 'python',
        stdin = false,

        args = {
          'D:\\Illya\\Visual studio\\Projects\\flint\\flint-host\\zig-build.py',
        },

        -- env = function()
        --   return {
        --     ZIG_FILE = vim.api.nvim_buf_get_name(0),
        --   }
        -- end,

        ignore_exitcode = true,
        stream = 'stdout',

        parser = function(output, bufnr)
          local diagnostics = {}

          local ok, data = pcall(vim.fn.json_decode, output)
          if not ok or type(data) ~= 'table' then return diagnostics end

          local current_file = vim.api.nvim_buf_get_name(bufnr)

          for _, err in ipairs(data) do
            -- ONLY attach if file matches buffer
            if err.file and current_file:find(err.file, 1, true) then
              table.insert(diagnostics, {
                lnum = err.line - 1,
                col = err.col - 1,
                message = err.message,
                severity = vim.diagnostic.severity.ERROR,
                source = 'zig',
              })
            end
          end

          return diagnostics
        end,
      }

      lint.linters_by_ft = {
        zig = { 'zig' },
        markdown = { 'markdownlint' },
      }

      local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })

      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = lint_augroup,
        callback = function()
          if vim.bo.modifiable then lint.try_lint() end
        end,
      })

      vim.api.nvim_create_user_command('LintRun', function() lint.try_lint() end, {})
    end,
  },
}
