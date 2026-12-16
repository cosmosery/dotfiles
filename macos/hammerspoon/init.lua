require("hs.ipc")
-- englishOnBlur = require("english_on_blur").start()

local obj = {}
obj.__index = obj

hs.loadSpoon("Vifari")
spoon.Vifari:start()

local ev = hs.eventtap.event
local types = ev.types
local keys = hs.keycodes.map

local directions = {
	[keys.h] = "left",
	[keys.j] = "down",
	[keys.k] = "up",
	[keys.l] = "right",
}

local switcherActive = false

cmdTabVim = hs.eventtap.new({
	types.keyDown,
	types.keyUp,
	types.flagsChanged,
}, function(e)
	local eventType = e:getType()
	local flags = e:getFlags()
	local key = e:getKeyCode()

	if eventType == types.flagsChanged then
		if not flags.cmd then
			switcherActive = false
		end
		return false
	end

	if eventType == types.keyDown and flags.cmd and key == keys.tab then
		switcherActive = true
		return false
	end

	if eventType == types.keyDown and key == keys.escape then
		switcherActive = false
		return false
	end

	if switcherActive and flags.cmd and directions[key] then
		return true, {
			ev.newKeyEvent({ "cmd" }, directions[key], eventType == types.keyDown),
		}
	end

	return false
end)

cmdTabVim:start()

-- BEGIN HYPER APP LAUNCHER
local hyper = { "ctrl", "alt", "cmd", "shift" }
local hyperApps = {
	t = "com.cmuxterm.app",
	b = "com.google.Chrome",
	o = "md.obsidian",
	k = "com.kakao.KakaoTalkMac",
	d = "com.hnc.Discord",
	m = "com.javis.tokenmonitor",
}

for key, bundleID in pairs(hyperApps) do
	hs.hotkey.bind(hyper, key, function()
		hs.application.launchOrFocusByBundleID(bundleID)
	end)
end
-- END HYPER APP LAUNCHER
