-- tree sitter latest config (11.26)
local parsers = {
  "go", 
  "gomod", 
  "gosum", 
  "gowork", 
  "yaml", 
  "python", 
  "bash",
  "lua", 
  "markdown", 
  "markdown_inline"
}

require("nvim-treesitter").install(parsers)

vim.api.nvim_create_autocmd("FileType", {
  pattern = parsers,
  callback = function()
    vim.treesitter.start()
  end,
})
