-- Rex keybindings. Loaded from init.lua.
-- List the merged result with `rex keymap`.

local directions = { h = "left", j = "down", k = "up", l = "right" }

-- Pane focus and movement with h/j/k/l (the arrow-key defaults still work)
for key, dir in pairs(directions) do
  rex.bind("alt+cmd+" .. key, "pane.focus." .. dir)
  rex.bind("alt+shift+cmd+" .. key, "pane.move." .. dir)
end

-- Resize mode: ctrl+cmd+r, then h/j/k/l or arrows (shift for big steps),
-- = to balance, enter or esc to leave. Exclusive, so nothing reaches the
-- terminal while resizing.
rex.mode("resize", { exclusive = true })
rex.bind("ctrl+cmd+r", "client.mode.enter", { name = "resize" })
for key, dir in pairs(directions) do
  for _, k in ipairs({ key, dir }) do
    rex.bind("resize/" .. k, "pane.resize", { direction = dir })
    rex.bind("resize/shift+" .. k, "pane.resize", { direction = dir, amount = 15 })
  end
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")

-- Tabs, macOS style (ctrl+tab / ctrl+shift+tab still work)
rex.bind("shift+cmd+[", "client.tab.previous")
rex.bind("shift+cmd+]", "client.tab.next")

-- Tools (actions defined in init.lua)
rex.bind("ctrl+cmd+g", "lazygit")
