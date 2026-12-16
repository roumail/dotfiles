local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- config.color_scheme = 'Batman'
config.font_size = 16
config.font = wezterm.font 'JetBrains Mono'
-- leader a perhaps so it doesn't clash with tmux
config.leader = { key = "b", mods = "CTRL", timeout_milliseconds = 1000 }
config.window_close_confirmation = 'NeverPrompt'
config.native_macos_fullscreen_mode = true
config.automatically_reload_config = false
config.disable_default_key_bindings = true
-- https://wezterm.org/config/lua/config/visual_bell.html
config.visual_bell = {
  fade_in_duration_ms = 75,
  fade_out_duration_ms = 75,
  target = 'CursorColor',
}
-- load plugin
local wez_tmux = wezterm.plugin.require("https://github.com/sei40kr/wez-tmux")
-- local wez_tmux = require("plugins.wez-tmux.plugin")
local helpers = require("helpers")
-- This process's glyph and colour (marks.lua), nil if it has none
local marks = require("marks")
local mark = marks.current()
local tabline = wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez")
local wez_sb_alert= wezterm.plugin.require("https://github.com/roumail/wez-status-bar-alert")
local wez_ws_alt = wezterm.plugin.require("https://github.com/roumail/wez-project-spaces")
-- local wez_ws_alt = require("plugins.wez-project-spaces.plugin")
local wez_timer = wezterm.plugin.require("https://github.com/roumail/wez-timer")
wez_tmux.apply_to_config(config)
wez_ws_alt.apply_to_config(config)
wez_timer.apply_to_config(config, {
  on_done = function(window, message)
    window:toast_notification("wezterm", message, nil, 5000)
    wez_sb_alert.notify(message, { timeout = 10 })
  end,
})

-- set_config_overrides also fires window-config-reloaded, skip those
local overriding_window = {}

wezterm.on("window-config-reloaded", function(window, pane)
  if overriding_window[window:window_id()] then
    overriding_window[window:window_id()] = nil
    return
  end
  wez_sb_alert.notify("Config reloaded")
end)

local status_sections = {
  tabline_a = {
    -- tabline takes a bare function, not one wrapped in a table with options
    function() return mark and (mark.glyph .. ' ') or '' end,
    'mode',
  },
  tab_active = {
    'index',
    helpers.processed_name ,
    { 'zoomed', padding = 0 },
  },
  tab_inactive = { 'index',  helpers.processed_name },
  tabline_x = {
    wez_sb_alert.component(),
    wez_timer.component(),
  },
  tabline_y = {},
  tabline_z = { "datetime" },
}
-- The default theme gives the active tab the same colors as the
-- workspace segment (blue on surface0), so they blend together.
-- Use Catppuccin Mocha peach on surface1 for the active tab instead.
-- The mode and workspace segments take this process's mark colour.
local theme_overrides = marks.theme(mark)
theme_overrides.tab = { active = { fg = "#fab387", bg = "#45475a" } }
tabline.setup({
  options = {
    theme_overrides = theme_overrides,
  },
  sections = status_sections,
})
tabline.apply_to_config(config)

config.keys = helpers.remove_key(config.keys, "%", "LEADER|SHIFT")
config.keys = helpers.remove_key(config.keys, "\"", "LEADER|SHIFT")
config.keys = helpers.remove_key(config.keys, "l", "LEADER")
config.keys = helpers.remove_key(config.keys, "s", "LEADER")
config.keys = helpers.remove_key(config.keys, "x", "LEADER")
config.keys = helpers.remove_key(config.keys, "&", "LEADER|SHIFT")
-- Select output of entire command when triple-clicking
config.mouse_bindings = {
  {
    event = { Down = { streak = 3, button = 'Left' } },
    action = wezterm.action.SelectTextAtMouseCursor 'SemanticZone',
    mods = 'NONE',
  },
}

if wezterm.target_triple == 'x86_64-pc-windows-msvc' then
  config.wsl_domains = {
    {
      -- The name of this specific domain.  Must be unique amonst all types
      -- of domain in the configuration file.
      name = 'WSL:Debian',

      -- The name of the distribution.  This identifies the WSL distribution.
      -- It must match a valid distribution from your `wsl -l -v` output in
      -- order for the domain to be useful.
      distribution = 'Debian',

      -- The username to use when spawning commands in the distribution.
      -- If omitted, the default user for that distribution will be used.

      -- username = "hunter",

      -- The current working directory to use when spawning commands, if
      -- the SpawnCommand doesn't otherwise specify the directory.

      default_cwd = "~",

      -- This approach doesn't work and always lands in cmd windows home

      -- default_prog = {'C:\\Windows\\System32\\wsl.exe', '--distribution', 'Debian'}
    },
  }
  config.default_domain = "WSL:Debian"
end

wezterm.on('format-window-title', function(tab, pane, tabs)
  local zoomed = ''
  if tab.active_pane.is_zoomed then
    zoomed = '[Z] '
  end

  local workspace = wezterm.mux.get_active_workspace()
  local workspaces = wezterm.mux.get_workspace_names()
  local num_workspaces = workspaces and #workspaces or 1
   return string.format(
    "%s%s%s [ws %d | tabs %d]",
    mark and (mark.glyph .. " ") or "",
    zoomed,
    workspace,
    num_workspaces,
    #tabs or 1
  )
end)

-- capture last command and working directory
local latest = {
  cwd = nil,
  cmd = nil,
}

wezterm.on('user-var-changed', function(window, pane, name, value)
  if name == 'WEZTERM_CWD' then
    latest.cwd = value
  elseif name == 'WEZTERM_CMD' then
    latest.cmd = value
  end
end)

wezterm.on('copy-cwd', function(window, pane)
  if latest.cwd then
    window:copy_to_clipboard(latest.cwd)
  end
end)

wezterm.on('copy-cmd', function(window, pane)
  if latest.cmd then
    window:copy_to_clipboard(latest.cmd)
  end
end)

-- Mark a tab as persistent to give it a distinct background.
-- Overrides belong to the GUI window, not the tab, so they're
-- reapplied whenever the window shows a different tab or workspace.
-- wezterm.GLOBAL survives config reloads, not restarts, and only
-- takes string keys, hence tostring on tab ids.
local PINNED_KEY = "pinned_tabs"
local pinned_colors = { background = "#171b22" }

local function is_pinned(tab)
  return (wezterm.GLOBAL[PINNED_KEY] or {})[tostring(tab:tab_id())] == true
end

local function apply_tab_colors(window)
  local tab = window:active_tab()
  if not tab then return end
  local pinned = is_pinned(tab)
  local overrides = window:get_config_overrides() or {}
  -- Compare against the window, not a cache: window_id() is the mux
  -- window, which changes with the workspace while the overrides don't
  if (overrides.colors ~= nil) == pinned then return end

  if pinned then
    -- `colors` is replaced wholesale, keep tabline's tab_bar colors
    local colors = {}
    for k, v in pairs(config.colors or {}) do colors[k] = v end
    for k, v in pairs(pinned_colors) do colors[k] = v end
    overrides.colors = colors
  else
    overrides.colors = nil
  end
  overriding_window[window:window_id()] = true
  window:set_config_overrides(overrides)
end

local function set_pinned(window, tab, on)
  local id = tostring(tab:tab_id())
  local pinned = {}
  for k, v in pairs(wezterm.GLOBAL[PINNED_KEY] or {}) do pinned[k] = v end
  pinned[id] = on or nil
  wezterm.GLOBAL[PINNED_KEY] = pinned
  apply_tab_colors(window)
end

wezterm.on('toggle-tab-colors', function(window, pane)
  local tab = window:active_tab()
  if not tab then return end
  local on = not is_pinned(tab)
  set_pinned(window, tab, on)
  wez_sb_alert.notify((on and "Pinned tab " or "Unpinned tab ") .. tab:get_title())
end)

-- `dj` (aliases.sh) sets DJ_SESSION to "<duration> [label]": start a
-- timer as LEADER T would. It clears the var on exit, which lands here
-- empty and is ignored.
wezterm.on('user-var-changed', function(window, pane, name, value)
  if name ~= 'DJ_SESSION' or value == '' then return end
  if wez_timer.start then wez_timer.start(window, value) end
end)

wezterm.on('update-status', function(window, pane)
  apply_tab_colors(window)
end)

-- A window in a WezTerm process of its own, in the pane's directory. Windows
-- of one process share the active workspace: switching project in one
-- switches them all.
local function new_process(window, pane)
  local cwd = pane:get_current_working_dir()
  local args
  if wezterm.target_triple:find("darwin") then
    args = { "open", "-na", "WezTerm", "--args" }
  else
    args = { wezterm.executable_dir .. "/wezterm-gui" }
  end
  for _, arg in ipairs({ "start", "--always-new-process" }) do
    table.insert(args, arg)
  end
  if cwd then
    table.insert(args, "--cwd")
    table.insert(args, cwd.file_path)
  end
  wezterm.background_child_process(args)
end

local my_keys = {
  {
    key = "p",
    mods = "ALT",
    action = wezterm.action.ActivateCommandPalette,
  },
  { key = "Backspace", mods = "CTRL", action = wezterm.action.SendString "\x1b\x7f" },
  -- {
  --   key = "Enter",
  --   mods = "ALT",
  --   action = wezterm.action.ToggleFullScreen,
  -- },
  {
    key = "c",
    mods = "CMD",
    action = wezterm.action.CopyTo "Clipboard",
  },
  {
    key = "v",
    mods = "CMD",
    action = wezterm.action.PasteFrom "Clipboard",
  },
  {
    key = "c",
    mods = "SHIFT|CTRL",
    action = wezterm.action.CopyTo "Clipboard",
  },
  {
    key = "v",
    mods = "SHIFT|CTRL",
    action = wezterm.action.PasteFrom "Clipboard",
  },
  {
    key = "q",
    mods = "LEADER",
    action = wezterm.action.QuitApplication,
  },
  {
    key = "R",
    mods = "LEADER|SHIFT",
    action = wezterm.action.ReloadConfiguration,
  },
  {
    key = "d",
    mods = "LEADER",
    action = wezterm.action.ShowDebugOverlay,
  },
  {
    key = "N",
    mods = "LEADER|SHIFT",
    -- On Windows the pane's directory is WSL's, which --cwd can't take
    action = wezterm.target_triple:find("windows")
      and wezterm.action.SpawnCommandInNewWindow { domain = "CurrentPaneDomain" }
      or wezterm.action_callback(new_process),
  },
  -- Scroll up/down to previous/next prompt
  {
    key = 'UpArrow', mods = 'LEADER',
    action = wezterm.action.ScrollToPrompt(-1)
  },
  {
    key = 'DownArrow', mods = 'LEADER',
    action = wezterm.action.ScrollToPrompt(1)
  },
  {key = "x", mods = "LEADER", action = wezterm.action.CloseCurrentPane({ confirm = false })},
  { key = "&", mods = "LEADER|SHIFT", action = wezterm.action.CloseCurrentTab({ confirm = false }) },
   -- splits
  {
    key = "|",
    mods = "LEADER|SHIFT",
    action = wezterm.action.SplitHorizontal { domain = "CurrentPaneDomain" },
  },
  {
    key = "-",
    mods = "LEADER",
    action = wezterm.action.SplitVertical { domain = "CurrentPaneDomain" },
  },
  { key = "b", mods = "LEADER", action = wezterm.action.ActivateLastTab },
  { key = "f", mods = "LEADER", action = wezterm.action.Search("CurrentSelectionOrEmptyString") },
  { key = "y", mods = "LEADER", action = wezterm.action.EmitEvent 'copy-cmd' },
  { key = "Y", mods = "LEADER|SHIFT", action = wezterm.action.EmitEvent 'copy-cwd'},
  { key = "m", mods = "LEADER", action = wezterm.action.EmitEvent 'toggle-tab-colors' },
  -- This process's mark: the next free one (marks.lua)
  { key = "M", mods = "LEADER|SHIFT", action = wezterm.action_callback(function() marks.next() end) },

  -- navigation
  { key = "h", mods = "LEADER", action = wezterm.action.ActivatePaneDirection "Left" },
  { key = "j", mods = "LEADER", action = wezterm.action.ActivatePaneDirection "Down" },
  { key = "k", mods = "LEADER", action = wezterm.action.ActivatePaneDirection "Up" },
  { key = "l", mods = "LEADER", action = wezterm.action.ActivatePaneDirection "Right" },

  -- Swapping Windows: https://github.com/sei40kr/wez-pain-control/blob/main/plugin/init.lua
  -- Ctrl+Backspace deletes a word, same as Alt+Backspace (as in alacritty config)
  { key = "Backspace", mods = "CTRL", action = wezterm.action.SendString "\x1b\x7f" },
  { key = "<", mods = "LEADER|SHIFT", action = wezterm.action.MoveTabRelative(-1) },
  { key = ">", mods = "LEADER|SHIFT", action = wezterm.action.MoveTabRelative(1) },
  {
    key = 'r',
    mods = 'LEADER',
    -- Activate the `resize_panes` keytable
    action = wezterm.action.ActivateKeyTable {
      name = 'resize_panes',
      -- Ensures the keytable stays active after it handles its
      -- first keypress.
      one_shot = false,
      -- Deactivate the keytable after a timeout.
      timeout_milliseconds = 1000,
    }
  },
}
for _, key in ipairs(my_keys) do
  table.insert(config.keys, key)
end
config.key_tables = config.key_tables or {}
config.key_tables.resize_panes = {
    helpers.resize_pane('j', 'Down'),
    helpers.resize_pane('k', 'Up'),
    helpers.resize_pane('h', 'Left'),
    helpers.resize_pane('l', 'Right'),
    -- Same keys as the Vim <C-w>< / <C-w>> window-border maps
    helpers.resize_pane('<', 'Left', 'SHIFT'),
    helpers.resize_pane('>', 'Right', 'SHIFT'),
}

local function make_typed_zone(direction, zone_type, zone_key, pair)
  local action = {}

  if direction == "forward" then
    action = { MoveForwardZoneOfType = zone_type }
  else
    action = { MoveBackwardZoneOfType = zone_type }
  end

  return {
    key = zone_key,
    mods = pair,
    action = wezterm.action.CopyMode(action),
  }
end

if wezterm.gui then
-- -- https://wezterm.org/config/lua/wezterm.gui/default_key_tables.html?h=backspace#weztermguidefault_key_tables
  local copy_mappings = {

    -- Typed zones layer
    -- p
    make_typed_zone("backward","Prompt","P","NONE"),
    make_typed_zone("forward","Prompt","p","NONE"),

    -- i
    make_typed_zone("backward","Input","I","NONE"),
    make_typed_zone("forward","Input","i","NONE"),

    -- o
    make_typed_zone("backward","Output","O","NONE"),
    make_typed_zone("forward","Output","o","NONE"),

    -- s
    { key = '(', mods = 'NONE', action = wezterm.action.CopyMode 'MoveBackwardSemanticZone' },
    { key = ')', mods = 'NONE', action = wezterm.action.CopyMode 'MoveForwardSemanticZone' },
    { key = 'Z', mods = 'SHIFT', action = wezterm.action.CopyMode { SetSelectionMode = 'SemanticZone' }}
  }

  for _, key in ipairs(copy_mappings) do
    table.insert(config.key_tables.copy_mode, key)
  end
end

return config
