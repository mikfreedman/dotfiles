-- Cycle macOS appearance: Auto -> Dark -> Light -> Auto
-- Hotkey: ctrl + option + command + P
--
-- Install: save as ~/.hammerspoon/appearance_cycle.lua and add
--   require("appearance_cycle")
-- to ~/.hammerspoon/init.lua, then reload the Hammerspoon config.

local M = {}

-- Auto has no public API, so this calls the private SkyLight function
-- that System Settings itself uses.
local function setAuto(on)
  local js = string.format([==[
    ObjC.import('Foundation');
    $.NSBundle.bundleWithPath('/System/Library/PrivateFrameworks/SkyLight.framework').load;
    ObjC.bindFunction('SLSSetAppearanceThemeSwitchesAutomatically', ['void', ['bool']]);
    $.SLSSetAppearanceThemeSwitchesAutomatically(%s);
  ]==], on and "true" or "false")
  local ok, _, err = hs.osascript.javascript(js)
  if not ok then
    print("appearance_cycle: setAuto failed: " .. hs.inspect(err))
  end
  return ok
end

local function setDark(on)
  local ok, _, err = hs.osascript.applescript(string.format(
    'tell application "System Events" to tell appearance preferences to set dark mode to %s',
    on and "true" or "false"))
  if not ok then
    print("appearance_cycle: setDark failed: " .. hs.inspect(err))
  end
  return ok
end

local function currentMode()
  local out = hs.execute("defaults read -g AppleInterfaceStyleSwitchesAutomatically 2>/dev/null")
  if out and out:match("1") then return "auto" end
  local style = hs.execute("defaults read -g AppleInterfaceStyle 2>/dev/null")
  if style and style:match("Dark") then return "dark" end
  return "light"
end

local nextMode = { auto = "dark", dark = "light", light = "auto" }
local label    = { auto = "Auto", dark = "Dark", light = "Light" }

function M.cycle()
  local target = nextMode[currentMode()]
  local ok
  if target == "auto" then
    ok = setAuto(true)
  else
    setAuto(false)
    ok = setDark(target == "dark")
  end
  hs.alert.closeAll()
  hs.alert.show(ok and ("Appearance: " .. label[target])
                    or ("Couldn't set appearance to " .. label[target]))
end

M.hotkey = hs.hotkey.bind({ "ctrl", "alt", "cmd" }, "p", M.cycle)

return M
