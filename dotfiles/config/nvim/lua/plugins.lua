local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " " -- Make sure to set `mapleader` before lazy so your mappings are correct

require("lazy").setup({
  "nvim-mini/mini.completion",
  "nvim-mini/mini.keymap",
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- Recommended by nvim-treesitter for reliable startup
    build = ":TSUpdate",
  },
  {
    "neovim/nvim-lspconfig"
  },
  "nvim-telescope/telescope.nvim",
  {
    "windwp/nvim-autopairs",
    config = function()
      require'nvim-autopairs'.setup{
        -- autopairs config
      }
    end

  },
  {
    "stevearc/conform.nvim",
    config = function()
      require("conform").setup({
        formatters_by_ft = {
          markdown = { "prettier" },
        },
        format_on_save = {
          timeout_ms = 500,
          lsp_format = "fallback",
        },
      })
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require'gitsigns'.setup{
        -- gitsigns config
      }
    end,
    dependencies = { 
      "nvim-lua/plenary.nvim" 
    }
  },
  {
      'tribela/transparent.nvim',
      event = 'VimEnter',
      config = true,
  },
  {
      'nvim-lualine/lualine.nvim',
      dependencies = { 'nvim-tree/nvim-web-devicons' },
  },
  {
      'MeanderingProgrammer/render-markdown.nvim',
      dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
      opts = {
        heading = {
          backgrounds = {},
        },
        code = {
            disable_background = true,
        },
      },
  },
  {
    "hedyhli/outline.nvim",
    config = function()
      -- Example mapping to toggle outline
      vim.keymap.set("n", "<leader>o", "<cmd>Outline<CR>", {
        desc = "Toggle Outline" 
      })

      require("outline").setup {
        -- Your setup opts here (leave empty to use defaults)
      }
    end,
  },
  --{ 
  --  'aveplen/ruscmd.nvim',
  --  config = function()
  --    require'ruscmd'.setup{}
  --  end
  --},
  {
    "alexmalder/yaml.nvim",
    ft = { "yaml" }, -- optional
    dependencies = {
      "folke/snacks.nvim", -- optional
      "nvim-telescope/telescope.nvim", -- optional
      "ibhagwan/fzf-lua" -- optional
    },
  },
  {
    "folke/trouble.nvim",
    opts = {
      focus = false,
      win = {
        position = "bottom",
        size = 12,
      },
    },
    cmd = "Trouble",
    keys = {
      -- project errors
      { "<space>t", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Workspace)" },
      -- file errors
      { "<space>d", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Diagnostics (Buffer)" },
    },
  },
  "mfussenegger/nvim-lint",
  {
    'romgrk/barbar.nvim',
    dependencies = {
      'lewis6991/gitsigns.nvim', -- OPTIONAL: for git status
      'nvim-tree/nvim-web-devicons', -- OPTIONAL: for file icons
    },
    init = function() vim.g.barbar_auto_setup = false end,
    opts = {
      -- lazy.nvim will automatically call setup for you. put your options here, anything missing will use the default:
      -- animation = true,
      -- insert_at_start = true,
      -- …etc.
    },
    version = '^1.0.0', -- optional: only update when a new 1.x version is released
  },
  {
    "Sang-it/reader.nvim",
    cmd = "Reader",
    opts = {},
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons", -- optional, but recommended
    },
    lazy = false, -- neo-tree will lazily load itself
  },

  {
      "alfaix/nvim-zoxide",
      dependencies = {"nvim-lua/plenary.nvim"},
      opts = {
          -- will define Z[!], Zt[!], Zw[!] for :cd, :tcd, :lcd respectively 
          -- set to false if you want to define different ones
          define_commands = true,
          -- path to zoxide executable; by default must be in $PATH
          path = "zoxide",
      }
  },
  -- optional for telescope integration
  {
      "nvim-telescope/telescope.nvim",
      opts = {
          -- your other telescope configuration is here
          extensions = {
              -- you can put theme options here, e.g.
              -- ["zoxide"] = require"telescope.themes".get_dropdown({})
              -- not that require"telescope.themes" will likely need moving 
              -- this to config() instead of opts depending on your lazy setup
              ["zoxide"] = {}
          }
      },
      config = function(_, opts)
          -- other stuff, such as require"telescope".setup(opts)
          -- you can skip this but tab completion for it won't be available 
          -- until it's lazy-loaded
          -- https://github.com/nvim-telescope/telescope.nvim?tab=readme-ov-file#extensions
          require"telescope".load_extension("zoxide")
      end
  },

  "hashivim/vim-terraform",
})
