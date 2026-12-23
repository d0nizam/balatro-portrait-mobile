-- The game.love of a launcher APK: this and an empty main.lua, nothing of the game. PortraitLauncher has
-- made the portrait game on the phone by the time LÖVE runs this; it goes over this one, and
-- from here on everything is as in an APK with the game inside.
local fs = love.filesystem

-- Before love.conf LÖVE may still have its save folder on /sdcard/Android/data. The
-- launcher works in the internal one.
if fs._setAndroidSaveExternal then fs._setAndroidSaveExternal(false) end

-- LÖVE only mounts what is in a folder of its own, so its save folder is the launcher's
-- for one call: files/portrait_launcher, beside files/save. The mount stays when the folder
-- changes back.
local save = fs.getIdentity()
fs.setIdentity("../portrait_launcher")
local mounted = fs.mount("game.love", "")
fs.setIdentity(save)
assert(mounted, "The game is not installed. Open the app from its icon.")

return assert(fs.load("conf.lua"))()
