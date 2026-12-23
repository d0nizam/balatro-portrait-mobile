-- Run by discord_sdk_test.py with the stand-in library in the search path.
io.stdout:setvbuf("no")
love = {system = {getOS = function() return "Android" end}, filesystem = {getInfo = function() end}}
G = {SETTINGS = {}, FUNCS = {}}
package.path = "src/?.lua;" .. package.path
require "portrait_discord"
local native = PORTRAIT_DISCORD.native
print(native.available(), native.report())
native.start() native.start()
local status = {name = "Балатро", details = "Анте 3 · The Hook", state = "1 200/5 000", start = 1766500000,
    large_image = "balatro_logo", large_text = "Balatro", small_image = "icon_joker", small_text = ""}
native.send(status) native.pump()
print(native.report())
status.start, status.details = 0, ""
native.send(status) native.pump()
print(native.report())
for _ = 1, 300 do native.send(status) native.pump() collectgarbage("step") end
print(native.error())
native.stop() native.pump() native.stop()
