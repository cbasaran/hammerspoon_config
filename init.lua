local math = require("hs.math")

HYPER = { "cmd", "alt", "ctrl", "shift" }
MEH = { "alt", "ctrl", "shift" }

local GRID_STEP = 1
local SIZE_PERCENT = 0.05

local function shrinkAxis(frame, posKey, sizeKey)
  local size = frame[sizeKey]
  local delta = size * SIZE_PERCENT
  frame[posKey] = frame[posKey] + delta
  frame[sizeKey] = size - 2 * delta
end

local function growAxis(frame, posKey, sizeKey)
  local size = frame[sizeKey]
  local delta = size /  ((1 - SIZE_PERCENT) * 2) / 10
  frame[posKey] = frame[posKey] - delta
  frame[sizeKey] = size + 2 * delta
end

hs.hotkey.bind(HYPER, "R", function()
  hs.reload()
end)
hs.alert.show("Config loaded")

--- change window size using arrows
hs.window.animationDuration = 0.1
hs.hotkey.bind(MEH, "C", function() -- Center focused window
  local win = hs.window.focusedWindow()
  if not win then return end
  local screen = win:screen()
  local max = screen:frame()

  local newW = max.w * (2/3)
  local newH = max.h * (3/4)
  local newX = max.x + (max.w - newW) / 2
  local newY = max.y + (max.h - newH) / 2

  win:setFrame(hs.geometry(newX, newY, newW, newH))
end)

-- Window size keys.
--------------------

hs.hotkey.bind(MEH, "H", function()
  local win = hs.window.focusedWindow()
  if not win then return end
  local f = win:frame()
  shrinkAxis(f, "x", "w")
  win:setFrame(f)
end)
hs.hotkey.bind(MEH, "L", function()
  local win = hs.window.focusedWindow()
  if not win then return end
  local f = win:frame()
  growAxis(f, "x", "w")
  win:setFrame(f)
end)
hs.hotkey.bind(MEH, "J", function()
  local win = hs.window.focusedWindow()
  if not win then return end

  local f = win:frame()
  shrinkAxis(f, "y", "h")
  win:setFrame(f)
end)
hs.hotkey.bind(MEH, "K", function()
  local win = hs.window.focusedWindow()
  if not win then return end
  local f = win:frame()
  growAxis(f, "y", "h")
  win:setFrame(f)
end)

-- Window position keys.
------------------------

hs.hotkey.bind(HYPER, "H", function()
  local win = hs.window.focusedWindow()
  if not win then return end
  local f = win:frame()
  f.x = f.x - 50
  win:setFrame(f)
end)

hs.hotkey.bind(HYPER, "L", function()
  local win = hs.window.focusedWindow()
  if not win then return end
  local f = win:frame()
  f.x = f.x + 50
  win:setFrame(f)
end)

hs.hotkey.bind(HYPER, "J", function()
  local win = hs.window.focusedWindow()
  if not win then return end
  local f = win:frame()
  f.y = f.y + 50
  win:setFrame(f)
end)

hs.hotkey.bind(HYPER, "K", function()
  local win = hs.window.focusedWindow()
  if not win then return end
  local f = win:frame()
  f.y = f.y - 50
  win:setFrame(f)
end)