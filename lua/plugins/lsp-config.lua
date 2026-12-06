return {
  'neovim/nvim-lspconfig',
  dependencies = {
    { 'mason-org/mason.nvim', opts = {} },
    'WhoIsSethDaniel/mason-tool-installer.nvim',

    { 'j-hui/fidget.nvim', opts = {} },

    'saghen/blink.cmp',
  },
  config = function()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end

        map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

        map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

        map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method('textDocument/documentHighlight', event.buf) then
          local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.document_highlight,
          })

          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.clear_references,
          })

          vim.api.nvim_create_autocmd('LspDetach', {
            group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
            callback = function(event2)
              vim.lsp.buf.clear_references()
              vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
            end,
          })
        end

        if client and client:supports_method('textDocument/inlayHint', event.buf) then
          map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
        end
      end,
    })

    local capabilities = require('blink.cmp').get_lsp_capabilities()

    local servers = {
      clangd = {
        on_init = function() vim.opt_local.expandtab = true end,
      },
      html = {
        capabilities = (function()
          local capabilities = vim.lsp.protocol.make_client_capabilities()
          capabilities.textDocument.completion.completionItem.snippetSupport = true
          return vim.tbl_deep_extend('force', capabilities, require('blink.cmp').get_lsp_capabilities())
        end)(),
        init_options = {
          configurationSection = { 'html', 'css', 'javascript' },
          embeddedLanguages = { css = true, javascript = true },
          provideFormatter = true,
        },
      },
      cssls = {
        capabilities = vim.tbl_deep_extend('force', vim.lsp.protocol.make_client_capabilities(), require('blink.cmp').get_lsp_capabilities()),
      },
      basedpyright = {
        venvPath = '.',
        venv = '.venv',
      },
      ruff = {},
      arduino_language_server = {
        cmd = {
          'arduino-language-server',
          '-cli-config',
          'C:/Users/1/AppData/Local/Arduino15/arduino-cli.yaml',
          '-fqbn',
          'arduino:avr:nano', -- Replace with your specific board FQBN

          -- Explicit paths are recommended on Windows if they aren't in your PATH:
          -- "-cli", "C:/Path/To/arduino-cli.exe",
          -- "-clangd", "C:/Path/To/clangd.exe"
        },
      },

      -- can be useful:
      --    https://github.com/pmizio/typescript-tools.nvim
      --
      -- But for many setups, the LSP (`ts_ls`) will work just fine
      vtsls = {
        root_dir = function(bufnr, on_dir) on_dir(vim.fn.getcwd()) end,
      },
      eslint = {
        root_dir = function(bufnr, on_dir) on_dir(vim.fn.getcwd()) end,
      },
      zls = {
        root_dir = function(bufnr, on_dir) on_dir(vim.fn.getcwd()) end,
      },
      --   omnisharp = {
      --     cmd = (function()
      --       local pid = tostring(vim.fn.getpid())
      --       if vim.fn.has 'win32' == 1 then
      --         local omnisharp_dll = vim.fn.stdpath 'data' .. '/mason/packages/omnisharp/libexec/OmniSharp.dll'
      --         return {
      --           'dotnet',
      --           omnisharp_dll,
      --           '-z',
      --           '--hostPID',
      --           pid,
      --           'DotNet:enablePackageRestore=false',
      --           '--encoding',
      --           'utf-8',
      --           '--languageserver',
      --         }
      --       end
      --
      --       return {
      --         'omnisharp',
      --         '-z',
      --         '--hostPID',
      --         pid,
      --         'DotNet:enablePackageRestore=false',
      --         '--encoding',
      --         'utf-8',
      --         '--languageserver',
      --       }
      --     end)(),
      --     root_dir = function(bufnr, on_dir)
      --       local util = require 'lspconfig.util'
      --       local fname = vim.api.nvim_buf_get_name(bufnr)
      --       on_dir(
      --         util.root_pattern '*.slnx'(fname)
      --           or util.root_pattern '*.sln'(fname)
      --           or util.root_pattern '*.csproj'(fname)
      --           or util.root_pattern 'omnisharp.json'(fname)
      --           or util.root_pattern 'function.json'(fname)
      --           or vim.fs.dirname(fname)
      --       )
      --     end,
      --     settings = {},
      --   }, -- C# / .NET IntelliSense
    }

    -- Ensure the servers and tools above are installed
    --
    -- To check the current status of installed tools and/or manually install
    -- other tools, you can run
    --    :Mason
    --
    -- You can press `g?` for help in this menu.
    local ensure_installed = {
      'lua-language-server', -- Lua Language server
      'stylua', -- Used to format Lua code
      'basedpyright',
      'biome',
      'clangd',
      'codelldb',
      'css-lsp',
      'debugpy',
      'harper-ls',
      'eslint-lsp',
      'html-lsp',
      'netcoredbg',
      'ruff',
      'vtsls',
      'js-debug-adapter',
      'zls',
      'codelldb',
      -- 'easy-dotnet',
      -- 'omnisharp', -- C# language server
      -- 'csharpier', -- C# formatter
      -- You can add other tools here that you want Mason to install
    }

    require('mason-tool-installer').setup { ensure_installed = ensure_installed }

    for name, server in pairs(servers) do
      server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
      vim.lsp.config(name, server)
      vim.lsp.enable(name)
    end
    require('lsp-file-operations').setup()

    vim.filetype.add {
      extension = {
        sc = 'bgfx',
      },
    }

    vim.treesitter.language.register('glsl', 'bgfx')

    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'bgfx',
      callback = function() vim.treesitter.start() end,
    })

    vim.lsp.config('bgfx_shader_analyzer', {
      cmd = { 'bgfx_shader_analyzer' },
      filetypes = { 'bgfx' },
      root_markers = { '.git' },
    })

    vim.lsp.enable 'bgfx_shader_analyzer'

    vim.lsp.config('harper_ls', {
      cmd = { 'harper-ls', '--stdio' },
      filetypes = {
        'markdown',
        'text',
        'gitcommit',
        'tex',
        'typst',
      },
      settings = {
        harper_ls = {
          dialect = 'British',
          linters = {
            SpellCheck = true,
            SpelledNumbers = true,
            AnA = true,
            SentenceCapitalization = true,
            UnclosedQuotes = true,
            WrongApostrophe = true,
            LongSentences = true,
            RepeatedWords = true,
            Spaces = true,
            Matcher = true,
            CorrectNumberSuffix = true,
            NumberSuffixCapitalization = true,
            MultipleSequentialPronouns = true,
            LinkingVerbs = true,
            AvoidCurses = true,
            TerminatingConjunctions = true,
          },
        },
      },
    })

    vim.lsp.enable 'harper_ls'

    -- Special Lua Config, as recommended by neovim help docs
    vim.lsp.config('lua_ls', {
      on_init = function(client)
        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
        end

        client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.api.nvim_get_runtime_file('', true),
          },
        })
      end,
      settings = {
        Lua = {},
      },
    })
    vim.lsp.enable 'lua_ls'
  end,
}
