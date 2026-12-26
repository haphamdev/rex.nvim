-- nvim_nav.lua: Ctrl+hjkl moves between Rex panes, unless the pane runs
-- Neovim. Then the key goes through to Neovim (rex.nvim), which moves between
-- its own windows and calls `rex focus` at its edge.
--
-- Link this file into ~/.config/rex/ and add to ~/.config/rex/init.lua:
--
--   require("nvim_nav")

local rex = rex ---@diagnostic disable-line: undefined-global

local TERMINAL_BLOCK = "com.superlogical.terminal"

-- True when the block's foreground program is Neovim. Returns false for a
-- block that isn't a terminal or when Rex can't describe its process.
local function is_nvim(block_id)
  if block_id == nil then
    return false
  end
  local ok, proc = pcall(rex.block.call, TERMINAL_BLOCK, "process", { block_id = block_id })
  if not ok or type(proc) ~= "table" or type(proc.foreground) ~= "table" then
    return false
  end
  return tostring(proc.foreground.argv0) == "nvim"
end

-- Key handlers can't queue client actions (pane.focus.*), so move focus with
-- the server method session.focus_direction instead.
local focus_keys = {
  ["ctrl+h"] = "left",
  ["ctrl+j"] = "down",
  ["ctrl+k"] = "up",
  ["ctrl+l"] = "right",
}

for key, direction in pairs(focus_keys) do
  rex.bind(key, function(ctx)
    if is_nvim(ctx.block_id) then
      return false -- let Neovim have the key
    end
    pcall(rex.session.focus_direction, { direction = direction })
    return true
  end)
end
