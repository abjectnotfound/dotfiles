-- Rex config: https://www.superlogical.com/rex/docs/customize/config
-- Read by the Rex server. Apply changes with `rex config reload`;
-- validate with `rex config check`.
--
-- require("name") loads ./name.lua from this directory.

-------------------------------------------------------------------------------
-- Actions
-------------------------------------------------------------------------------

local TERMINAL = "com.superlogical.terminal"

-- The working directory of the focused terminal, or nil if it can't be found.
-- Prefers the foreground process's actual cwd (works without shell
-- integration), then the directory the shell last reported via OSC 7.
local function focused_cwd()
  local proc = rex.block.call(TERMINAL, "process", {})
  if proc and proc.foreground and proc.foreground.cwd then
    return proc.foreground.cwd
  end
  local reported = rex.block.call(TERMINAL, "pwd", {})
  local pwd = reported and reported.pwd
  if pwd then
    -- file://host/path -> /path (percent-escapes decoded)
    pwd = pwd:gsub("^file://[^/]*", "")
    return (pwd:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
  end
end

rex.action{
  name = "lazygit",
  title = "Open Lazygit",
  description = "Open lazygit in a split beside the focused pane, in its directory.",
  category = "Tools",
  keywords = "git lazygit",
  run = function(ctx)
    local _, err = rex.session.new_split{
      direction = "horizontal",
      side = "after",
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = { command = { "lazygit" }, cwd = focused_cwd() },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

-------------------------------------------------------------------------------
-- Resume rules
-------------------------------------------------------------------------------

-- Reopen Neovim sessions on restore. Neovim reports `nvim -S <file>` when it
-- writes a session (see config/nvim/lua/config/autocmds.lua). Only session
-- files in this directory are trusted, since -S runs the file as a script.
-- LazyVim's persistence.nvim saves its sessions here too.
rex.set("resume.trust.nvim", {
  command = { "nvim", "-S", rex.match.under("~/.local/state/nvim/sessions") },
})

-------------------------------------------------------------------------------
-- Keybindings
-------------------------------------------------------------------------------

require("keys")
