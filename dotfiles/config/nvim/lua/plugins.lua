local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "

require("lazy").setup({
  "nvim-mini/mini.completion",
  "nvim-mini/mini.keymap",
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
  },
  {
    "neovim/nvim-lspconfig"
  },
  {
    "nvim-telescope/telescope.nvim",
  },
  {
    "windwp/nvim-autopairs",
    config = function()
      require'nvim-autopairs'.setup{
        -- autopairs config
      }
    end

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
  {
    "alexmalder/yaml.nvim",
    ft = { "yaml" },
    dependencies = {
      "folke/snacks.nvim",
      "nvim-telescope/telescope.nvim",
      "ibhagwan/fzf-lua"
    },
  },
  {
    "stevearc/conform.nvim",
    config = function()
      require("conform").setup({
        formatters_by_ft = {
          markdown = { "prettier" },
          nix = { "nixfmt" },
          yaml = { "prettier" }, -- or yamlfmt
          terraform = { "terraform_fmt" },
          tf = { "terraform_fmt" },
          hcl = { "terraform_fmt" },
        },
        format_on_save = {
          timeout_ms = 500,
          lsp_format = "fallback",
        },
      })
    end,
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
      "lewis6991/gitsigns.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    init = function() vim.g.barbar_auto_setup = false end,
    opts = {
      -- …etc.
    },
    --version = '^1.0.0',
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
      "nvim-tree/nvim-web-devicons",
    },
    lazy = false,
  },

  {
      "alfaix/nvim-zoxide",
      dependencies = {"nvim-lua/plenary.nvim"},
      opts = {
          define_commands = true,
          path = "zoxide",
      }
  },
  -- optional for telescope integration
  {
      "nvim-telescope/telescope.nvim",
      opts = {
          extensions = {
              ["zoxide"] = {}
          }
      },
      config = function(_, opts)
          require"telescope".load_extension("zoxide")
      end
  },
  "hashivim/vim-terraform",
  --{ 
  --  'aveplen/ruscmd.nvim',
  --  config = function()
  --    require'ruscmd'.setup{}
  --  end
  --},
})
