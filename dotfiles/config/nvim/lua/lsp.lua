-- 1. Setup mini.completion (and optional mini.icons / mini.snippets)
local MiniCompletion = require('mini.completion')

MiniCompletion.setup({
  lsp_completion = {
    source_func = 'omnifunc',
    auto_setup = true,
    process_items = function(items, base)
      -- Force case-insensitive matching by lowercasing both sides
      local base_lower = base:lower()
      local filtered = vim.tbl_filter(function(item)
        local word = item.filterText or item.label or ''
        return word:lower():find(base_lower, 1, true) ~= nil
      end, items)

      return MiniCompletion.default_process_items(filtered, '')
    end,
  },
})

-- 2. Attach mini.completion's omnifunc when any LSP attaches
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    vim.bo[args.buf].omnifunc = 'v:lua.MiniCompletion.completefunc_lsp'
  end,
})

-- 3. Pass mini.completion capabilities to all LSP servers
vim.lsp.config('*', {
  capabilities = require('mini.completion').get_lsp_capabilities(),
})

-- 4. Enable the four language servers (Neovim 0.11+)
vim.lsp.enable({
  'yamlls',
  'pyright',
  'bashls',
  'gopls',
  'nil_ls'
})

-- 5. Setup gopls
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      semanticTokens = true,
      semanticTokenTypes = {
        string = false,
        number = false,
      },
    },
  },
})

require("lint").linters_by_ft = {
  markdown = { "markdownlint-cli2" },
}

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  pattern = "*.md",
  callback = function()
    require("lint").try_lint()
  end,
})
