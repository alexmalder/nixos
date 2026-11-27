local map = vim.api.nvim_set_keymap
local opts = { noremap = true, silent = true }

-- visual
map('v', '<', '<gv', opts)
map('v', '>', '>gv', opts)

-- fm
map('n', 'f', ':Telescope find_files<CR>', opts)
map('n', 'r', ':Telescope live_grep<CR>', opts)

-- spaces
map('n', '<space>y', ':YAMLTelescope<CR>', opts)
map('n', '<space>v', ':YAMLView<CR>', opts)
map('n', '<space>l', ':vertical resize -15<CR>', opts)
map('n', '<space>h', ':vertical resize +15<CR>', opts)
map('n', '<space>j', ':resize -15<CR>', opts)
map('n', '<space>k', ':resize +15<CR>', opts)
map('n', '<space>b', ':Buffers<CR>', opts)
map('n', 'gd', '<Cmd>lua require"telescope.builtin".lsp_definitions()<CR>', opts)

-- zoxide
map('n', 'cd', '* <Cmd>lua require"telescope".extensions.zoxide.list(require"telescope.themes".get_ivy({layout_config={height=8},border=false}))<CR>', opts)

local t = function(str)
  return vim.api.nvim_replace_termcodes(str, true, true, true)
end

-- mini completion

--local imap_expr = function(lhs, rhs)
  --vim.keymap.set('i', lhs, rhs, { expr = true })
--end
--imap_expr('<Tab>', [[pumvisible() ? "\<C-n>" : "\<Tab>"]])
--imap_expr('<S-Tab>', [[pumvisible() ? "\<C-p>" : "\<S-Tab>"]])

local map_multistep = require('mini.keymap').map_multistep

map_multistep('i', '<Tab>',   { 'pmenu_next' })
map_multistep('i', '<S-Tab>', { 'pmenu_prev' })
map_multistep('i', '<CR>',    { 'pmenu_accept', 'minipairs_cr' })
map_multistep('i', '<BS>',    { 'minipairs_bs' })
