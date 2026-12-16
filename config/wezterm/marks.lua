-- ~/.config/wezterm/marks.lua: each WezTerm process (LEADER N opens one)
-- takes a mark, a glyph and a colour, so its windows can be told apart in
-- the window title and the tab bar. WezTerm can't set the Dock icon.
--
-- A process takes the first mark no running process holds. Claims are files
-- in $XDG_STATE_HOME/wezterm/marks, one per mark, holding the claimer's pid;
-- a claim whose process has gone is free, so nothing cleans them up.
local wezterm = require 'wezterm'
local nf = wezterm.nerdfonts
local M = {}

-- Catppuccin Mocha, leaving out the copy and search modes' yellow and green
-- and the active tab's peach
M.marks = {
  { glyph = nf.md_star, color = '#89b4fa' },
  { glyph = nf.md_heart, color = '#f38ba8' },
  { glyph = nf.md_lightning_bolt, color = '#cba6f7' },
  { glyph = nf.md_leaf, color = '#94e2d5' },
  { glyph = nf.md_moon_waning_crescent, color = '#b4befe' },
  { glyph = nf.md_diamond_stone, color = '#f5c2e7' },
  { glyph = nf.md_anchor, color = '#89dceb' },
  { glyph = nf.md_fire, color = '#eba0ac' },
}

local state = os.getenv('XDG_STATE_HOME') or (wezterm.home_dir .. '/.local/state')
M.dir = state .. '/wezterm/marks'

local function read(path)
  local f = io.open(path, 'r')
  if not f then return nil end
  local line = f:read('*l')
  f:close()
  return line
end

local function write(path, text)
  local f = io.open(path, 'w')
  if not f then return false end
  f:write(text, '\n')
  f:close()
  return true
end

-- A pid can be reused, so a claim holds only while a WezTerm GUI has it
local function is_gui(pid)
  local info = pid and wezterm.procinfo.get_info_for_pid(pid)
  return info ~= nil and (info.name or ''):find('wezterm%-gui') ~= nil
end

-- The first mark after `after` (wrapping round) that is free or already
-- this process's, claimed for it; nil when all are held, or the claims
-- can't be written. Gives up `after`'s claim when it moves to another
function M.claim(after)
  local pid = tostring(wezterm.procinfo.pid())
  wezterm.run_child_process({ 'mkdir', '-p', M.dir })
  local start = after or 0
  for offset = 1, #M.marks do
    local i = (start + offset - 1) % #M.marks + 1
    local path = M.dir .. '/' .. i
    local holder = read(path)
    if holder == pid or not is_gui(tonumber(holder)) then
      if not write(path, pid) then return nil end
      if after and after ~= i and read(M.dir .. '/' .. after) == pid then
        os.remove(M.dir .. '/' .. after)
      end
      return i
    end
  end
  return nil
end

-- This process's mark, claimed when the config is first read in it: kept in
-- wezterm.GLOBAL, which lasts the process's life, across config reloads.
-- Only a GUI claims one (`wezterm cli` reads the config too), and not on
-- Windows, which has no mkdir to run
function M.current()
  local i = wezterm.GLOBAL.mark
  if i == nil and not wezterm.target_triple:find('windows')
      and is_gui(wezterm.procinfo.pid()) then
    i = M.claim() or 0
    wezterm.GLOBAL.mark = i
  end
  return M.marks[i or 0]
end

-- Moves this process to the next free mark, and reloads the config so the
-- tab bar takes its colour
function M.next()
  local i = M.claim(wezterm.GLOBAL.mark or 0)
  if not i then return end
  wezterm.GLOBAL.mark = i
  wezterm.reload_configuration()
end

-- tabline's theme_overrides for a mark: its colour for the mode and
-- workspace sections, in normal mode only so copy and search mode still show
function M.theme(mark)
  if not mark then return {} end
  return {
    normal_mode = {
      a = { fg = '#181825', bg = mark.color },
      b = { fg = mark.color, bg = '#313244' },
    },
  }
end

return M
