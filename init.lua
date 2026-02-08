local math = require("hs.math")
hs.application.enableSpotlightForNameSearches(true)
HYPER = { "cmd", "alt", "ctrl", "shift" }
MEH = { "alt", "ctrl", "shift" }

hs.hotkey.bind(HYPER, "R", function()
  hs.reload()
end)

local function nextValue(list, value, lmb)
  if value then
    for i, n in ipairs(list) do
      if i > 1 and lmb(list[i - 1]) == lmb(value) then
        return n
      end
    end
  end
  return list[1] 
end

local function windowId(w)
  return w:id()
end

local function switchTo(applicationName)
  local t = hs.application.get(applicationName)
  if t then
    if t:pid() == hs.application.frontmostApplication():pid() then
      w = nextValue(t:allWindows(), t:focusedWindow(), windowId)
      w:focus()
    end
    t:activate()
  end
end

hs.hotkey.bind(HYPER, "T", function()
  switchTo("iTerm2")
end)
hs.hotkey.bind(HYPER, "W", function()
  switchTo("Google Chrome")
end)
hs.hotkey.bind(HYPER, "D", function()
  switchTo("code")
end)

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

hs.hotkey.bind(HYPER, "A", function()
    local wf = hs.window.filter.defaultCurrentSpace
    local windows = wf:getWindows()
    if #windows > 1 then
        windows[2]:focus() -- Focus the 'next' window in the stack
    end
end)

-- 1. Create a filter for windows on the current screen/space
local wf = hs.window.filter.new():setCurrentSpace(true):setDefaultFilter{}

local function cycleWindows()
  local windows = wf:getWindows()
  if #windows <= 1 then return end
  local pick = false
  local targetWindow = windows[1]
  local currentWindow = hs.window.frontmostWindow()
  for i, w in ipairs(windows) do
    if w:id() == currentWindow:id() then
      pick = true
    elseif pick then
      targetWindow = w
    end
  end
  targetWindow:focus()
end

-- 3. Bind to your Mouse Button (e.g., Button 4)
hs.hotkey.bind(HYPER, "B", function()
    cycleWindows()
end)

local function previousWindow()
    currentWindow = hs.window.frontmostWindow()
      local windows = wf:getWindows()
      local targetWindow = windows[#windows]
      if #windows <= 1 then return end
      for i, w in ipairs(windows) do
        if targetWindow:id() == currentWindow:id() then
          targetWindow = w
          break
        end
        targetWindow = w
      end
    targetWindow:focus()
end

-- 3. Bind to your Mouse Button (e.g., Button 4)
hs.hotkey.bind(HYPER, "A", function()
  previousWindow()
end)

swa2 = hs.eventtap.event.properties.scrollWheelEventDeltaAxis2
tap = hs.eventtap.new({hs.eventtap.event.types.scrollWheel}, function(event)
  deltaAxis2 = event:getProperty(swa2)
  if deltaAxis2 == 0 then
    return
  end
  local c = hs.spaces.focusedSpace() + deltaAxis2
  if c < 1 then return end
  print(c)
  if deltaAxis2 == -1 then
    hs.spaces.gotoSpace(c - 1)
  elseif deltaAxis2 == 1 then
  end
end)
tap:start()

hs.alert.show("Config loaded")