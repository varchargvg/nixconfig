local wezterm = require 'wezterm'

local config = {}

-- Colors (Catppuccin Mocha)
config.colors = {
  foreground = '#ffffff',
  background = '#000000',

  cursor_bg = '#ffffff',
  cursor_fg = '#000000',
  cursor_border = '#ffffff',

  selection_fg = '#000000',
  selection_bg = '#ffffff',

  ansi = {
    '#1f1f1f', -- black (Surface1)
    '#D71921', -- red
    '#ffffff', -- green
    '#e0e0e0', -- yellow
    '#ffffff', -- blue
    '#cccccc', -- pink
    '#b8b8b8', -- teal
    '#cccccc', -- white (Subtext1)
  },

  brights = {
    '#2b2b2b', -- black (Surface2)
    '#D71921', -- red
    '#ffffff', -- green
    '#e0e0e0', -- yellow
    '#ffffff', -- blue
    '#cccccc', -- pink
    '#b8b8b8', -- teal
    '#a3a3a3', -- white (Subtext0)
  },

  tab_bar = {
    active_tab = {
      bg_color = '#D71921',
      fg_color = '#000000',
    },

    inactive_tab = {
      bg_color = '#141414',
      fg_color = '#cccccc',
    },

    inactive_tab_hover = {
      bg_color = '#1f1f1f',
      fg_color = '#ffffff',
    },

    new_tab = {
      bg_color = '#141414',
      fg_color = '#ffffff',
    },

    new_tab_hover = {
      bg_color = '#1f1f1f',
      fg_color = '#ffffff',
    },
  },
}

-- Window
config.window_close_confirmation = 'NeverPrompt'
config.show_tab_index_in_tab_bar = true
config.show_close_tab_button_in_tabs = false
config.window_decorations = 'NONE'
config.default_cursor_style = 'SteadyBlock'
config.enable_scroll_bar = false
config.window_frame = {
  inactive_titlebar_bg = 'none',
  active_titlebar_bg = 'none',
}
config.window_padding = {
  left = 0,
  right = 0,
  top = 0,
  bottom = 0,
}
config.initial_cols = 100
config.initial_rows = 30

-- Shell
config.default_prog = { 'zsh' }

-- Scrollback
config.scrollback_lines = 10000

-- Selection
config.selection_word_boundary = ' \t\n{}()[]\'\"`'

-- Disable update checks
config.check_for_updates = false

-- Keybindings
config.keys = {
  -- Ctrl+F: fzf directory navigation
  {
    key = 'F',
    mods = 'CTRL',
    action = wezterm.action.SendString(
      'cd $(fd . /mnt/work /mnt/work/dev/ /run /run/current-system ~/.local/ ~/ --max-depth 2 | fzf)\r'
    ),
  },
  -- Ctrl+T: tmux-sessionizer
  {
    key = 'T',
    mods = 'CTRL',
    action = wezterm.action.SendString 'tmux-sessionizer\r',
  },
  -- Ctrl+Y: Paste
  {
    key = 'Y',
    mods = 'CTRL',
    action = wezterm.action.PasteFrom 'Clipboard',
  },
  -- Alt+W: Copy
  {
    key = 'W',
    mods = 'ALT',
    action = wezterm.action.CopyTo 'Clipboard',
  },
  -- Super+Shift+Return: New window
  {
    key = 'Enter',
    mods = 'SUPER|SHIFT',
    action = wezterm.action.SpawnWindow,
  },
}

wezterm.on('format-tab-title', function(tab, tabs, panes, config, hover, max_width)
  local title = tab.tab_title
  if not title or #title == 0 then
    title = tab.active_pane.title
  end
  title = wezterm.truncate_right(title, max_width - 2)

  if tab.is_active then
    return {
      { Background = { Color = '#D71921' } },
      { Foreground = { Color = '#000000' } },
      { Text = ' ' .. title .. ' ' },
    }
  end
  return ' ' .. title .. ' '
end)

return config
