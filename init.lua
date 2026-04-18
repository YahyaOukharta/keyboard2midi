-- MIDI output device
local midiDevice = hs.midi.new("IAC Driver") -- Change name if your IAC bus is different

-- State storage
local midiHotkeys = {}
local isMidiMode = true
local midiMenu = hs.menubar.new()

-- Helper function for binding
-- mode can be "trigger" (press down=127, up=0) or "toggle" (each press switches between 0 and 127)
local function bindCC(key, ccNum, mode)
  mode = mode or "trigger"
  local hk
  
  -- Check if it's a modifier key (hs.hotkey doesn't support these as base keys)
  local modifiers = {ctrl=true, control=true, shift=true, alt=true, option=true, cmd=true, command=true, fn=true, capslock=true}
  local flagName = key:lower()
  
  if modifiers[flagName] then
    -- Normalize flag name
    if flagName == "control" then flagName = "ctrl" end
    if flagName == "option" then flagName = "alt" end
    if flagName == "command" then flagName = "cmd" end
    
    local state = 0
    local lastWasDown = false
    
    local tap = hs.eventtap.new({hs.eventtap.event.types.flagsChanged}, function(evt)
      local flags = evt:getFlags()
      local isDown = flags[flagName]
      
      -- Only act if the specific flag we care about changed
      if isDown ~= lastWasDown then
        lastWasDown = isDown
        if mode == "toggle" then
          if isDown then
            state = state == 0 and 127 or 0
            midiDevice:sendCommand("controlChange", {controllerNumber = ccNum, controllerValue = state, channel = 1})
          end
        else
          -- trigger mode
          local val = isDown and 127 or 0
          midiDevice:sendCommand("controlChange", {controllerNumber = ccNum, controllerValue = val, channel = 1})
        end
      end
      
      -- Return true to block the modifier from the system while in MIDI mode
      return true
    end)
    
    -- Mock the hotkey object interface for consistency
    hk = {
      enable = function() tap:start() end,
      disable = function() tap:stop() end,
      _isTap = true
    }
  else
    if mode == "toggle" then
      local state = 0
      hk = hs.hotkey.new({}, key, function()
        state = state == 0 and 127 or 0
        midiDevice:sendCommand("controlChange", {controllerNumber = ccNum, controllerValue = state, channel = 1})
      end)
    else
      -- trigger mode (default)
      hk = hs.hotkey.new({}, key,
        function() midiDevice:sendCommand("controlChange", {controllerNumber = ccNum, controllerValue = 127, channel = 1}) end,
        function() midiDevice:sendCommand("controlChange", {controllerNumber = ccNum, controllerValue = 0, channel = 1}) end
      )
    end
  end
  
  table.insert(midiHotkeys, hk)
  if isMidiMode then hk:enable() end
  return hk
end

local function updateStatus()
  if isMidiMode then
    midiMenu:setTitle("🎹 MIDI")
  else
    midiMenu:setTitle("⌨️ Normal")
  end
end

local function setMidiMode(enabled)
  isMidiMode = enabled
  for _, hk in ipairs(midiHotkeys) do
    if isMidiMode then hk:enable() else hk:disable() end
  end
  updateStatus()
  local msg = isMidiMode and "MIDI Mode: ON" or "MIDI Mode: OFF"
  hs.alert.show(msg, 1.5)
end

-- Bind the toggle key (=)
-- This key remains active in both modes to allow switching back and forth
hs.hotkey.bind({}, "=", function()
  setMidiMode(not isMidiMode)
end)

-- Initial UI setup
updateStatus()

-- Available keys for MIDI mapping:
-- Arrow keys: "left", "right", "up", "down"
-- Number pad: "pad0", "pad1", "pad2", "pad3", "pad4", "pad5", "pad6", "pad7", "pad8", "pad9"
-- Number pad operators: "pad+", "pad-", "pad*", "pad/", "pad.", "padEnter", "padClear"
-- Function keys: "f1", "f2", "f3", "f4", "f5", "f6", "f7", "f8", "f9", "f10", "f11", "f12", "f13", "f14", "f15", "f16", "f17", "f18", "f19", "f20"
-- Special keys: "space", "tab", "return", "escape", "delete", "forwarddelete", "help"
-- Modifier keys: "cmd", "alt", "ctrl", "shift", "capslock", "fn"
-- Media keys: "volumeup", "volumedown", "mute", "brightnessup", "brightnessdown"
-- Other keys: "home", "end", "pageup", "pagedown", "insert", "printscreen", "scrolllock", "pause"

-- Bind keys to CC numbers

----- for large keyboard
-- bindCC("pad0",     11) -- Looper Undo
-- bindCC("padEnter", 12) -- Looper Clear

----- for small keyboard
bindCC("space",    10) -- Looper Record
bindCC("left",     13) -- Looper Undo
bindCC("right",    14) -- Looper Clear
bindCC("ctrl",     15, "toggle") -- Toggle Mapping
