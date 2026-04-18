-- MIDI output device
local midiDevice = hs.midi.new("IAC Driver") -- Change name if your IAC bus is different

-- Helper function for binding
local function bindCC(key, ccNum)
  hs.hotkey.bind({}, key,
    function() midiDevice:sendCommand("controlChange", {controllerNumber = ccNum, controllerValue = 127, channel = 1}) end,
    function() midiDevice:sendCommand("controlChange", {controllerNumber = ccNum, controllerValue = 0, channel = 1}) end
  )
end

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
bindCC("space",    10) -- Looper Record
bindCC("pad0",     11) -- Looper Undo
bindCC("padEnter", 12) -- Looper Clear
bindCC("left",     13) -- Left button
bindCC("right",    14) -- Right button

