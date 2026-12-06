return {
  'ThePrimeagen/harpoon',
  branch = 'harpoon2',
  dependencies = { 'nvim-lua/plenary.nvim' },

  config = function()
    local harpoon = require 'harpoon'

    -- REQUIRED
    harpoon:setup()
    -- REQUIRED

    vim.keymap.set('n', '<leader>a', function() harpoon:list():add() end, { desc = 'Harpoon: [A]dd file to list' })
    vim.keymap.set('n', '<C-e>', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = 'Harpoon: Open window' })

    vim.keymap.set('n', '<leader>h', function() harpoon:list():select(1) end, { desc = 'Harpoon: Select file 1' })
    vim.keymap.set('n', '<leader>j', function() harpoon:list():select(2) end, { desc = 'Harpoon: Select file 2' })
    vim.keymap.set('n', '<leader>k', function() harpoon:list():select(3) end, { desc = 'Harpoon: Select file 3' })
    vim.keymap.set('n', '<leader>l', function() harpoon:list():select(4) end, { desc = 'Harpoon: Select file 4' })

    -- Toggle previous & next buffers stored within Harpoon list
    vim.keymap.set('n', '<C-S-P>', function() harpoon:list():prev() end, { desc = 'Harpoon: Go to previous file' })
    vim.keymap.set('n', '<C-S-N>', function() harpoon:list():next() end, { desc = 'Harpoon: Go to next file' })

    -- basic telescope configuration
    local conf = require('telescope.config').values
    local function toggle_telescope(harpoon_files)
      local file_paths = {}
      for _, item in ipairs(harpoon_files.items) do
        table.insert(file_paths, item.value)
      end

      require('telescope.pickers')
        .new({}, {
          prompt_title = 'Harpoon',
          initial_mode = 'normal',
          finder = require('telescope.finders').new_table {
            results = file_paths,
          },
          previewer = conf.file_previewer {},
          sorter = conf.generic_sorter {},
        })
        :find()
    end

    vim.keymap.set('n', '<leader>sm', function() toggle_telescope(harpoon:list()) end, { desc = '[S]earch [M]arks' })
  end,
}
