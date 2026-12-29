-- The pictures of mods on a phone: which are read at the start, which wait for a card to
-- show them, and which go again.
--
--     luajit tests/mod_pictures_test.lua
--
-- Steamodded and LÖVE are stood in for; the code under test is the real one, from
-- src/portrait_layouts.lua.
local here = arg[0]:match("^(.*)/[^/]+$") or "."
local failed = 0
local function check(name, got, want)
    if want == nil then want = true end
    if got == want then return print("ok   " .. name) end
    failed = failed + 1
    print(("FAIL %s\n       got  %s\n       want %s"):format(name, tostring(got), tostring(want)))
end

local files, decoded = {}, {}
local os_name = "Android"
local function data(path)
    local f = files[path]
    decoded[#decoded + 1] = path
    return {path = path, getWidth = function() return f.w end, getHeight = function() return f.h end, getSize = function() return f.w * f.h * 4 end}
end
local function u32(n) return string.char(math.floor(n / 2^24), math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256) end
love = {
    system = {getOS = function() return os_name end},
    data = {newDataView = function(file, from, size) return {getString = function() return file.bytes:sub(from + 1, from + size) end} end},
    image = {newImageData = function(file, h) return h and {w = file, h = h} or data(file.path) end},
    graphics = {
        getSystemLimits = function() return {texturesize = 8192} end,
        newImage = function(d, settings)
            local made = {path = d.path, dpi = settings.dpiscale}
            function made:getWidth() return d:getWidth() / settings.dpiscale end
            function made:getHeight() return d:getHeight() / settings.dpiscale end
            function made:setMipmapFilter(mode, level) self.level = level end
            return made
        end,
    },
}
NFS = {
    getInfo = function(path) return files[path] end,
    newFileData = function(path)
        local f = assert(files[path], path)
        return {path = path, bytes = "\137PNG\r\n\26\n" .. u32(13) .. "IHDR" .. u32(f.w) .. u32(f.h) .. "....", getSize = function() return 32 end}
    end,
}
G = {FRAMES = {DRAW = 0}}
SMODS = {}
-- As src/game_object.lua of Steamodded 26 has it, without the languages.
SMODS.Atlas = {order = {}}
SMODS.Atlas.__index = SMODS.Atlas
function SMODS.Atlas:inject()
    self.full_path = "mod/assets/2x/" .. self.path
    self.image_data = love.image.newImageData(NFS.newFileData(self.full_path))
    self.image = love.graphics.newImage(self.image_data, {mipmaps = true, dpiscale = 2})
    self.columns = self.image:getWidth() / self.px
    self.image:setMipmapFilter("linear", 2)
end
function SMODS.Atlas.pre_inject_class()
    for _, atlas in ipairs(SMODS.Atlas.order) do if atlas.columns then atlas.columns = atlas.image:getWidth() / atlas.px end end
end
function SMODS.Atlas.inject_class()
    SMODS.Atlas.pre_inject_class()
    for _, atlas in ipairs(SMODS.Atlas.order) do atlas:inject() end
end
local function add(name, w, h)
    files["mod/assets/2x/" .. name] = {w = w, h = h}
    files["mod/assets/1x/" .. name] = {w = w / 2, h = h / 2}
    local atlas = setmetatable({path = name, px = 71}, SMODS.Atlas)
    SMODS.Atlas.order[#SMODS.Atlas.order + 1] = atlas
    return atlas
end

local source = assert(io.open(here .. "/../src/portrait_layouts.lua")):read("*a")
assert(loadstring(source:sub((assert(source:find("-- ── Pictures of mods", 1, true)))), "=pictures"))()

local first = add("first.png", 4260, 7040)     -- 114 MB
local many = {}
for i = 1, 6 do many[i] = add("many" .. i .. ".png", 1420, 5720) end -- 31 MB each
local huge = add("huge.png", 5680, 7600)       -- 165 MB
local wide = add("wide.png", 14200, 380)       -- 21 MB, wider than the graphics chip takes
local icon = add("icon.png", 64, 64)
local drawn_on = add("drawn_on.png", 2840, 1900)

os_name = "Windows"
portrait_hook_smods_pictures()
check("a computer reads them as before", SMODS.portrait_pictures_hooked == nil)
SMODS.portrait_pictures_hooked, os_name = nil, "Android"
portrait_hook_smods_pictures()
local new_image_data, new_image = love.image.newImageData, love.graphics.newImage
-- A mod that hooks in after us and draws on one of its own.
local inject = SMODS.Atlas.inject
function SMODS.Atlas:inject()
    inject(self)
    if self == drawn_on then self.pixels = self.image_data self.image = love.graphics.newImage(self.image_data, {dpiscale = 2}) end
end
SMODS.Atlas.inject_class()

check("what fits in the first 128 MB, the small ones and the one drawn on are read", table.concat(decoded, " "),
    "mod/assets/2x/first.png mod/assets/2x/icon.png mod/assets/2x/drawn_on.png")
check("the size of one that waits", many[1].columns, 10)
check("LÖVE gets its functions back", love.image.newImageData == new_image_data and love.graphics.newImage == new_image)
check("the pixels a mod asks for are the picture's", drawn_on.pixels.path, "mod/assets/2x/drawn_on.png")
check("and its own picture stays", rawget(drawn_on, "image") ~= nil)

-- A mod that reads a large sheet of its own, and makes an empty one, while an atlas is loaded.
files["other/sheet.png"] = {w = 2840, h = 3800}
local theirs, empty
local new_file_data = NFS.newFileData
NFS.newFileData = function(path)
    if path:find("many6") and not theirs then
        theirs, empty = false, love.image.newImageData(8, 8)
        theirs = love.image.newImageData(NFS.newFileData("other/sheet.png"))
    end
    return new_file_data(path)
end
many[6]:inject()
NFS.newFileData = new_file_data
check("another mod's picture read meanwhile is a real one", theirs.path, "other/sheet.png")
check("and so is one it makes", empty.w, 8)
check("the atlas still waits for its own", many[6].portrait_picture and many[6].portrait_picture.path, "mod/assets/2x/many6.png")

decoded = {}
local shown = many[1].image
check("a card shows it: read", shown.path .. " " .. shown.dpi, "mod/assets/2x/many1.png 2")
check("with Steamodded's mipmap setting", shown.level, 2)
check("and once", many[1].image == shown and #decoded, 1)
check("too heavy: the small version, the same size to the game", huge.image.path .. " " .. huge.image:getWidth(), "mod/assets/1x/huge.png 2840")
check("too wide for the graphics chip: the same", wide.image.path .. " " .. wide.image:getWidth(), "mod/assets/1x/wide.png 7100")

for i = 2, 6 do local _ = many[i].image end
check("all on the screen at once: none goes", many[1].image == shown)
G.FRAMES.DRAW = 100
for i = 3, 6 do local _ = many[i].image end
add("late.png", 1420, 5720):inject()
local _ = SMODS.Atlas.order[#SMODS.Atlas.order].image
check("past 192 MB the ones not seen go", many[1].image ~= shown and many[1].image.path, "mod/assets/2x/many1.png")
decoded = {}
_ = many[6].image
check("those on the screen stay", #decoded, 0)

decoded = {}
SMODS.Atlas.inject_class()
check("the language changes: the same are read, the rest only when shown", table.concat(decoded, " "),
    "mod/assets/2x/first.png mod/assets/2x/icon.png mod/assets/2x/drawn_on.png")

files["mod/assets/2x/broken.png"] = nil
local ok = pcall(inject, setmetatable({path = "broken.png", px = 71}, SMODS.Atlas))
check("one that is missing is an error, as before", ok, false)
check("and LÖVE gets its functions back then too", love.image.newImageData == new_image_data and love.graphics.newImage == new_image)

print(failed == 0 and "all passed" or failed .. " failed")
os.exit(failed == 0 and 0 or 1)
