return {
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'nvim-neotest/nvim-nio',
      'rcarriga/nvim-dap-ui',
      'theHamsta/nvim-dap-virtual-text',
      'williamboman/mason.nvim',
      'jay-babu/mason-nvim-dap.nvim',
    },

    config = function()
      local dap = require 'dap'
      local dapui = require 'dapui'

      require('mason').setup()

      require('mason-nvim-dap').setup {
        automatic_installation = true,
        ensure_installed = { 'netcoredbg', 'debugpy', 'codelldb', 'js-debug-adapter' },
      }

      require('nvim-dap-virtual-text').setup()
      dapui.setup()

      dap.listeners.before.attach.dapui_config = function() dapui.open() end
      dap.listeners.before.launch.dapui_config = function() dapui.open() end
      -- dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
      -- dap.listeners.before.event_exited.dapui_config = function() dapui.close() end

      vim.fn.sign_define('DapBreakpoint', {
        text = '🔴',
        texthl = 'Error',
      })

      vim.fn.sign_define('DapStopped', {
        text = '▶',
        texthl = 'String',
      })

      local mason_path = vim.fn.stdpath 'data' .. '/mason/packages'

      local python_path = vim.fn.has 'win32' == 1 and (mason_path .. '/debugpy/venv/Scripts/pythonw.exe') or (mason_path .. '/debugpy/venv/bin/pythonw')

      dap.adapters.python = {
        type = 'executable',
        command = python_path,
        args = { '-m', 'debugpy.adapter' },
      }

      dap.configurations.python = {
        {
          type = 'python',
          request = 'launch',
          console = 'integratedTerminal',
          name = 'Launch file',
          program = '${file}',
          pythonPath = function() return 'python' end,
        },
      }

      local codelldb = mason_path .. '/codelldb/extension/adapter/codelldb'
      if vim.fn.has 'win32' == 1 then codelldb = codelldb .. '.exe' end

      dap.adapters.codelldb = {
        type = 'server',
        port = '${port}',
        executable = {
          command = codelldb,
          args = { '--port', '${port}' },
        },
      }

      -- ── TypeScript / JavaScript (js-debug-adapter) ──

      local js_debug_adapter = mason_path .. '/js-debug-adapter/js-debug-adapter.cmd'

      dap.adapters['pwa-node'] = {
        type = 'server',
        host = 'localhost',
        port = '${port}',
        executable = {
          command = js_debug_adapter,
          args = { '${port}' },
        },
      }

      dap.configurations.typescript = {
        {
          type = 'pwa-node',
          request = 'launch',
          console = 'integratedTerminal',
          name = 'Launch file',
          program = '${file}',
          cwd = '${workspaceFolder}',
          runtimeExecutable = 'node',
        },
      }

      dap.configurations.javascript = dap.configurations.typescript

      -- ── Zig ──

      local function zig_build(cb)
        vim.fn.jobstart({ 'zig', 'build' }, {
          stdout_buffered = true,
          stderr_buffered = true,
          on_exit = function(_, code)
            if code == 0 then
              cb()
            else
              print 'zig build failed'
            end
          end,
        })
      end

      dap.configurations.zig = {
        {
          name = 'Launch Zig Program',
          type = 'codelldb',
          request = 'launch',
          program = function()
            local cwd = vim.fn.getcwd()
            local out = cwd .. '/zig-out/bin'
            local files = vim.fn.readdir(out)

            for _, f in ipairs(files) do
              local path = out .. '/' .. f
              if vim.fn.executable(path) == 1 then return path end
            end

            error 'No zig binary found. Run zig build first.'
          end,
          cwd = '${workspaceFolder}',
          stopOnEntry = false,
        },
      }

      vim.keymap.set('n', '<F5>', function()
        if vim.bo.filetype == 'zig' then
          zig_build(function() dap.continue() end)
        else
          dap.continue()
        end
      end, { desc = 'Debug: Start/Continue' })

      vim.keymap.set('n', '<F12>', function() dap.step_into() end, { desc = 'Debug: Step Into' })
      vim.keymap.set('n', '<F10>', function() dap.step_over() end, { desc = 'Debug: Step Over' })
      vim.keymap.set('n', '<F9>', function() dap.step_out() end, { desc = 'Debug: Step Out' })

      vim.keymap.set('n', '<leader>b', function() dap.toggle_breakpoint() end, { desc = 'Debug: Toggle Breakpoint' })
      vim.keymap.set('n', '<leader>B', function() dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, { desc = 'Debug: Set Breakpoint' })

      vim.keymap.set('n', '<F7>', function() dapui.toggle() end, { desc = 'Debug: UI Toggle' })

      vim.keymap.set('n', '<leader>dC', function() dap.run_to_cursor() end, { desc = 'Run to cursor' })
      vim.keymap.set('n', '<leader>dr', function() dap.repl.toggle() end, { desc = 'Toggle DAP REPL' })
      vim.keymap.set('n', '<leader>dj', function() dap.down() end, { desc = 'Go down stack frame' })
      vim.keymap.set('n', '<leader>dk', function() dap.up() end, { desc = 'Go up stack frame' })

      vim.api.nvim_set_hl(0, 'DapBreak', { fg = '#e51400' })
      vim.api.nvim_set_hl(0, 'DapStop', { fg = '#ffcc00' })

      local breakpoint_icons = vim.g.have_nerd_font
          and {
            Breakpoint = '',
            BreakpointCondition = '',
            BreakpointRejected = '',
            LogPoint = '',
            Stopped = '',
          }
        or {
          Breakpoint = '●',
          BreakpointCondition = '⊜',
          BreakpointRejected = '⊘',
          LogPoint = '◆',
          Stopped = '⭔',
        }

      for type, icon in pairs(breakpoint_icons) do
        local tp = 'Dap' .. type
        local hl = (type == 'Stopped') and 'DapStop' or 'DapBreak'
        vim.fn.sign_define(tp, { text = icon, texthl = hl, numhl = hl })
      end
    end,
  },
}
