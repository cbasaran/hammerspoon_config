local math = require("hs.math")

HYPER = { "cmd", "alt", "ctrl", "shift" }
MEH = { "alt", "ctrl", "shift" }

local function terminal()
  print("terminal")
end
hs.hotkey.bind(HYPER, "T", function()
  print("aa")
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

local function getUniqueWindows()
    local wf = hs.window.filter.defaultCurrentSpace
    local uniqueWindows = {} -- Our result list
    local windows = wf:getWindows()
    local seenApps = {}
    print("Gathering unique windows")
    for i, win in ipairs(windows) do
      local app = win:application()
      local bundleId = app:bundleID() or app:path() -- Use path as fallback for CLI tools
      -- If we haven't recorded a window for this app yet
      if not seenApps[bundleId] then
          table.insert(uniqueWindows, win)
          seenApps[bundleId] = true -- Mark this app as "seen"
          print("Add", win:title(), bundleId)
      else
          print("Skip", win:title(), bundleId)
      end
    end
    return uniqueWindows
end

-- 1. Create a filter for windows on the current screen/space
local wf = hs.window.filter.new():setCurrentSpace(true):setDefaultFilter{}

local function cycleWindows()
  local windows = getUniqueWindows() -- wf:getWindows()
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
    uWindows = getUniqueWindows()
    currentWindow = hs.window.frontmostWindow()
      local windows = uWindows -- wf:getWindows()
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

-- SMART KEYS

-- Configuration Constants
local TRIGGER_KEY    = 't'
local FOCUS_KEYS     = {'w', 'd'}
local ASSIGN_WINDOW  = 2.0 
local SETTINGS_KEY   = "persistent_window_map"

-- Initialize Filter (nil currentSpace ensures global search)
local globalFilter = hs.window.filter.new():setCurrentSpace(nil)

-- Helper functions for storage
local function getMap() return hs.settings.get(SETTINGS_KEY) or {} end
local function setMap(map) hs.settings.set(SETTINGS_KEY, map) end

local lastTriggerTime = 0

-- 🛠️ Core Handler
local function handleWindowAction(key)
    local currentTime = hs.timer.secondsSinceEpoch()
    local windowMap = getMap()
    local keyLabel = key:upper()

    -- 1. Assignment Logic
    if (currentTime - lastTriggerTime) < ASSIGN_WINDOW then
        local win = hs.window.focusedWindow()
        if win then
            windowMap[key] = win:id()
            setMap(windowMap)
            hs.alert.show("📍 Saved [" .. keyLabel .. "] to Disk", 0.8)
        end
        lastTriggerTime = 0 
    else
        -- 2. Persistent Focus Logic
        local winID = windowMap[key]
        if not winID then
            hs.alert.show("⚠️ [" .. keyLabel .. "] is empty")
            return
        end

        -- Search across all spaces using the filter
        local windows = globalFilter:getWindows()
        local targetWin = nil
        
        for _, w in ipairs(windows) do
            if w:id() == winID then
                targetWin = w
                break
            end
        end
        
        if targetWin then
            targetWin:focus()
            hs.alert.show("🪟 " .. targetWin:title(), 0.4)
        else
            hs.alert.show("⚠️ Window not found", 0.6)
        end
    end
end

-- 🎯 Trigger Action (T)
hs.hotkey.bind(HYPER, TRIGGER_KEY, function()
    lastTriggerTime = hs.timer.secondsSinceEpoch()
    hs.alert.show("🎯 Assign Mode", 0.6)
end)

-- ⌨️ Bindings (W, S)
for _, key in ipairs(FOCUS_KEYS) do
    hs.hotkey.bind(HYPER, key, function() handleWindowAction(key) end)
end