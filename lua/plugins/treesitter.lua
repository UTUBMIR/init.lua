return {
  'nvim-treesitter/nvim-treesitter',
  dependencies = {
    {
      'JoosepAlviste/nvim-ts-context-commentstring',
      opts = { enable_autocmd = false },
    },
  },
  config = function()
    local parsers = {
      'arduino',
      'bash',
      'c',
      'c_sharp',
      'cpp',
      'css',
      'diff',
      'dockerfile',
      'gitignore',
      'glsl',
      'html',
      'http',
      'javascript',
      'json',
      'jsx',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'powershell',
      'python',
      'query',
      'sql',
      'tsx',
      'typescript',
      'vim',
      'vimdoc',
      'xml',
      'zig',
    }
    require('nvim-treesitter').install(parsers)

    -- Setup context_commentstring to provide jsx-aware commentstrings for
    -- native `gc` (`vim._comment`). Native commenting in Neovim 0.10+ uses
    -- `vim.filetype.get_option("commentstring")` via treesitter highlights
    -- (`bo.commentstring` in `jsx/highlights.scm`). That requires the `jsx`
    -- parser; on Windows the `jsx` parser often fails to compile, so fallback
    -- to `// %s` for `jsx_element`. Patch `vim.filetype.get_option` to use
    -- `ts_context_commentstring` for js/ts families, which correctly returns
    -- `{/* %s */}` inside `jsx_element` / `jsx_fragment` without needing the
    -- `jsx` parser.
    local ok, ts_cms = pcall(require, 'ts_context_commentstring')
    if ok then ts_cms.setup { enable_autocmd = false } end

    local orig_get_option = vim.filetype.get_option
    ---@diagnostic disable-next-line: duplicate-set-field
    vim.filetype.get_option = function(filetype, option)
      if option == 'commentstring' then
        if
          filetype == 'javascript'
          or filetype == 'javascriptreact'
          or filetype == 'typescript'
          or filetype == 'typescriptreact'
          or filetype == 'jsx'
          or filetype == 'tsx'
        then
          local ok2, cs = pcall(function()
            return require('ts_context_commentstring.internal').calculate_commentstring()
          end)
          if ok2 and cs and cs ~= '' then return cs end
        end
      end
      return orig_get_option(filetype, option)
    end

    -- c_sharp parser handles the cs filetype. Also add `javascriptreact` /
    -- `typescriptreact` which are the filetypes for `.jsx` / `.tsx` but are
    -- missing from `parsers` (which are parser names, not filetypes).
    local filetypes = vim.list_extend(vim.deepcopy(parsers), { 'cs', 'javascriptreact', 'typescriptreact' })
    vim.api.nvim_create_autocmd('FileType', {
      pattern = filetypes,
      callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
    })
  end,
}
