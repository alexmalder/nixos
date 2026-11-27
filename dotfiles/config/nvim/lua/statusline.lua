-- CosmicInk config for lualine
-- Author: Yeeloman
-- MIT license, see LICENSE for more details.

-- Main configuration for setting up lualine.nvim statusline plugin

-- Default Theme Colors: Mapped to the provided Kitty colorscheme
local colors = {
  BG = '#000000',       -- background
  FG = '#9E7878',       -- foreground / color7
  RED_LOW = '#9e3c3c',  -- color1 (low contrast red)
  RED_LIGHT = '#bd5555',-- color9 (lighter red)
  GRAY_DARK = '#5e4747',-- color8 (dark gray/red for subtle transparent text)
  YELLOW = '#b89d7e',   -- color11
  CYAN = '#759e9c',     -- color14
  GREEN = '#8ba385',    -- color10
  BLUE = '#758ca1',     -- color12
  MAGENTA = '#a8748e',  -- color13
  VIOLET = '#8c5a73',   -- color5
  ORANGE = '#9c8265',   -- color3
}

-- Helper functions for mode checking
local function is_normal_mode()
  local mode = vim.fn.mode()
  return mode == 'n' or mode == 'no'
end

local function is_insert_replace_mode()
  local mode = vim.fn.mode()
  return mode == 'i' or mode == 'ic' or mode == 'R' or mode == 'Rv'
end

-- Color getters for different states
local function get_transparent_colors(gui)
  return {
    fg = colors.GRAY_DARK,
    bg = 'NONE',
    gui = gui or 'none',
  }
end

local function get_active_red_colors(gui)
  return {
    fg = colors.BG,
    bg = colors.RED_LOW,
    gui = gui or 'bold',
  }
end

local function get_accent_red_colors(gui)
  return {
    fg = colors.RED_LOW,
    bg = 'NONE',
    gui = gui or 'bold',
  }
end

-- Condition: Hide in width (only show the statusline when the window width is greater than 80)
local function hide_in_width()
  return vim.fn.winwidth(0) > 80
end

-- Function to create a separator component based on side
local function create_separator(side)
  return {
    function()
      return side == 'left' and '' or ''
    end,
    color = function()
      if is_normal_mode() then
        return { fg = colors.GRAY_DARK, bg = 'NONE' }
      else
        return { fg = colors.RED_LOW, bg = 'NONE' }
      end
    end,
    padding = {
      left = 0,
    },
  }
end

-- Function to create a mode-based component (e.g., location, progress)
local function create_mode_based_component(content, icon)
  return {
    content,
    icon = icon,
    color = function()
      if is_normal_mode() then
        return get_transparent_colors('bold')
      else
        return get_active_red_colors('bold')
      end
    end,
  }
end

-- Function to get the current mode indicator as a single character
local function mode()
  local mode_map = {
    n = 'N', i = 'I', v = 'V', [''] = 'V', V = 'V',
    c = 'C', no = 'N', s = 'S', S = 'S', ic = 'I',
    R = 'R', Rv = 'R', cv = 'C', ce = 'C', r = 'R',
    rm = 'M', ['r?'] = '?', ['!'] = '!', t = 'T',
  }
  return mode_map[vim.fn.mode()] or '[UNKNOWN]'
end

-- Config
local config = {
  options = {
    component_separators = '',
    section_separators = '',
    theme = {
      normal = {
        c = {
          fg = colors.GRAY_DARK,
          bg = 'NONE',
        },
      },
      inactive = {
        c = {
          fg = colors.GRAY_DARK,
          bg = 'NONE',
        },
      },
    },
    disabled_filetypes = {
      'neo-tree',
      'undotree',
      'sagaoutline',
      'diff',
    },
  },
  sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {},
    lualine_x = {},
    lualine_y = {},
    lualine_z = {},
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {
      {
        'location',
        color = { fg = colors.GRAY_DARK, bg = 'NONE', gui = 'bold' },
      },
    },
    lualine_x = {
      {
        'filename',
        color = { fg = colors.GRAY_DARK, bg = 'NONE', gui = 'bold,italic' },
      },
    },
    lualine_y = {},
    lualine_z = {},
  },
}

-- Helper functions
local function ins_left(component)
  table.insert(config.sections.lualine_c, component)
end

local function ins_right(component)
  table.insert(config.sections.lualine_x, component)
end

-- LEFT
ins_left {
  mode,
  color = function()
    if is_normal_mode() then
      return get_transparent_colors('bold')
    else
      return get_active_red_colors('bold')
    end
  end,
  padding = { left = 1, right = 1 },
}

ins_left(create_separator('left'))

ins_left {
  function()
    return vim.fn.fnamemodify(vim.fn.getcwd(), ':t')
  end,
  icon = ' ',
  color = function()
    if is_normal_mode() then
      return get_transparent_colors()
    else
      return get_accent_red_colors()
    end
  end,
}

ins_left(create_separator('right'))

ins_left {
  'filename',
  color = function()
    if is_normal_mode() then
      return get_transparent_colors()
    else
      return get_accent_red_colors()
    end
  end,
}

ins_left(create_separator('left'))

-- REMOVED: The first pyramid block was here

ins_left {
  function()
    local git_status = vim.b.gitsigns_status_dict
    if git_status then
      return string.format('+%d ~%d -%d', git_status.added or 0, git_status.changed or 0, git_status.removed or 0)
    end
    return ''
  end,
  color = function()
    if is_normal_mode() then
      return get_transparent_colors('bold')
    else
      return get_accent_red_colors('bold')
    end
  end,
  cond = hide_in_width,
}

ins_left {
  'searchcount',
  color = function()
    if is_normal_mode() then
      return get_transparent_colors('bold')
    else
      return get_accent_red_colors('bold')
    end
  end,
}

-- RIGHT
ins_right {
  function()
    local reg = vim.fn.reg_recording()
    return reg ~= '' and '[' .. reg .. ']' or ''
  end,
  color = function()
    if is_normal_mode() then
      return get_transparent_colors('bold')
    else
      return get_accent_red_colors('bold')
    end
  end,
  cond = function()
    return vim.fn.reg_recording() ~= ''
  end,
}

ins_right {
  'selectioncount',
  color = function()
    if is_normal_mode() then
      return get_transparent_colors('bold')
    else
      return get_accent_red_colors('bold')
    end
  end,
}

ins_right {
  function()
    local msg = 'No Active Lsp'
    local buf_ft = vim.api.nvim_buf_get_option(0, 'filetype')
    local clients = vim.lsp.get_clients()
    if next(clients) == nil then
      return msg
    end
    local lsp_short_names = {
      pyright = 'py',
      tsserver = 'ts',
      rust_analyzer = 'rs',
      lua_ls = 'lua',
      clangd = 'c++',
      bashls = 'sh',
      jsonls = 'json',
      html = 'html',
      cssls = 'css',
      tailwindcss = 'tw',
      dockerls = 'docker',
      sqlls = 'sql',
      yamlls = 'yml',
    }
    for _, client in ipairs(clients) do
      local filetypes = client.config.filetypes
      if filetypes and vim.fn.index(filetypes, buf_ft) ~= -1 then
        return lsp_short_names[client.name] or client.name:sub(1, 2)
      end
    end
    return msg
  end,
  icon = ' ',
  color = function()
    if is_normal_mode() then
      return get_transparent_colors('bold')
    else
      return get_accent_red_colors('bold')
    end
  end,
}

-- REMOVED: The second pyramid block was here

ins_right(create_separator('right'))

ins_right(create_mode_based_component('location', nil))

ins_right(create_separator('left'))

ins_right {
  'branch',
  icon = ' ',
  --[[ Truncates and formats Git branch names for display in lualine:
    First segment: Uppercase, truncated to 1 character.
    Middle segments: Lowercase, truncated to 1 character.
    Last segment: Unchanged.
    Separator: › between truncated segments and the last segment.
  ]]
  fmt = function(branch)
    if branch == '' or branch == nil then
      return 'No Repo'
    end

    local function truncate_segment(segment, max_length)
      if #segment > max_length then
        return segment:sub(1, max_length)
      end
      return segment
    end

    local segments = {}
    for segment in branch:gmatch('[^/]+') do
      table.insert(segments, segment)
    end

    for i = 1, #segments - 1 do
      segments[i] = truncate_segment(segments[i], 1)
    end

    if #segments == 1 then
      return segments[1]
    end

    segments[1] = segments[1]:upper()
    for i = 2, #segments - 1 do
      segments[i] = segments[i]:lower()
    end

    local truncated_branch = table.concat(segments, '', 1, #segments - 1) .. '›' .. segments[#segments]

    local max_total_length = 15
    if #truncated_branch > max_total_length then
      truncated_branch = truncated_branch:sub(1, max_total_length) .. '…'
    end

    return truncated_branch
  end,
  color = function()
    if is_normal_mode() then
      return get_transparent_colors('bold')
    else
      return get_accent_red_colors('bold')
    end
  end,
}

ins_right(create_separator('right'))

ins_right(create_mode_based_component('progress', nil))

require('lualine').setup(config)
