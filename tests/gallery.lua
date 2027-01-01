-- Headless integration test. Real KOReader widgets, gestures, geometry and
-- BlitBuffer. Replace platform UI, network and file locations with test doubles.
local lfs = require("lfs")
package.loaded["libs/libkoreader-lfs"] = lfs
local fixture = require("tests/fixtures/album")
local root = assert(arg[1],"Pass KOReader and koreader-base source trees")
package.path = package.path..";"..root.."/frontend/?.lua;"..assert(arg[2]).."/?.lua"
table.pack = table.pack or function(...) return {n=select("#",...),...} end
local loaded = package.loaded
local dir = os.tmpname()
os.remove(dir)
assert(lfs.mkdir(dir))
assert(lfs.mkdir(dir.."/cache"))
loaded.datastorage = {getSettingsDir=function() return dir end,getDataDir=function() return dir end}
loaded.device = {
    hasKeys=function() return false end,
    hasExitOptions=function() return true end,
    screen={getWidth=function() return 100 end,getHeight=function() return 120 end},
}
loaded["ffi/util"] = {orderedPairs=pairs}
loaded.logger = {warn=function() end}
loaded.gettext = function(s) return s end
loaded["ui/time"] = {}
loaded.optmath = {}
local online = true
loaded["ui/network/manager"] = {
    isConnected=function() return online end,
    runWhenConnected=function(_,cb) if online then cb() end end,
}
local cancel = false
loaded["ui/trapper"] = {
    wrap=function(_,cb) cb() end,
    dismissableRunInSubprocess=function(_,task)
        if cancel then return false end
        return true,task()
    end,
}
local popup,shown,refresh
local ui = {
    nextTick=function(_,cb) cb() end,
    show=function(_,widget,mode)
        if mode then shown=widget refresh=mode else popup=widget end
    end,
    close=function(_,widget)
        if widget==shown then widget:onCloseWidget() shown=nil else popup=nil end
    end,
    setDirty=function(_,widget,mode) assert(widget==shown) refresh=mode end,
}
loaded["ui/uimanager"] = ui
for _,name in ipairs({"buttondialog","confirmbox","infomessage","inputdialog"}) do
    loaded["ui/widget/"..name] = {new=function(_,obj)
        obj.onShowKeyboard=function() end
        obj.getInputText=function() return fixture.link end
        return obj
    end}
end
local Client = require("protichhobi/network/client")
Client.fetch=function(_,url)
    if url==fixture.link then return fixture.html({"a","b","c"}),url end
    return "\255\216"..url:match("/pw/(%a)=")
end
require("protichhobi/image/processor").decode=function(bytes,w,h)
    return bytes:sub(3):rep(w*h)
end
local plugin = dofile("main.lua"):new{ui={menu={registerToMainMenu=function() end}}}
plugin.path = "."
local menu = {}
plugin:addToMainMenu(menu)
local sorter = require("ui/menusorter")
for _,kind in ipairs({"reader","filemanager"}) do
    local order = require("ui/elements/"..kind.."_menu_order")
    local items = {["KOMenu:menu_buttons"]={}, tools={}, setting={}}
    plugin:addToMainMenu(items)
    local sorted = sorter:sort(items,order)
    local tools = assert(sorter:findById(sorted,"tools"))
    assert(sorter:findById(tools,"protichhobi"))
end
local function open() menu.protichhobi.callback() end
local function press(label)
    for _,row in ipairs(popup.buttons) do
        for _,button in ipairs(row) do
            if button.text:find(label,1,true) then return button.callback() end
        end
    end
    error("Missing control "..label)
end
local Event = require("ui/event")
local function gesture(name,x)
    assert(shown:handleEvent(Event:new("Gesture",{ges=name,pos={x=x,y=10}})))
end
open()
press("Save")
press("Sync now")
assert(shown and shown.index==1 and refresh=="full",popup and popup.text)
local BB = require("ffi/blitbuffer")
local screen = BB.new(100,120,BB.TYPE_BB8)
shown:paintTo(screen,0,0)
screen:free()
-- UIManager offers unconsumed events to KOReader's active screenshot widget.
-- Exercise its real gesture matching without writing a device screenshot.
loaded["ui/bidi"] = {}
loaded["apps/filemanager/filemanagerutil"] = {}
loaded.util = loaded.util or {}
loaded.datastorage.getFullDataDir = function() return dir end
loaded.device.hasKeyboard = function() return false end
loaded.device.hasScreenKB = loaded.device.hasKeyboard
loaded.device.isTouchDevice = function() return true end
loaded.device.screen.scaleBySize = function() return 20 end
loaded["ui/time"].s = function(n) return n end
local shooter = require("ui/widget/screenshoter"):new{}
local captures = 0
shooter.onTapDiagonal = function() captures=captures+1 return true end
shooter.onSwipeDiagonal = shooter.onTapDiagonal
local function tryCapture(ges)
    local event = Event:new("Gesture",ges)
    if not shown:handleEvent(event) then shooter:handleEvent(event) end
    assert(shown.index==1 and plugin.cfg.image_style=="ordered")
end
tryCapture{ges="two_finger_tap",span=150,time=2}
assert(captures==1,"Gallery blocked the screenshot tap")
tryCapture{ges="swipe",distance=150,time=4}
assert(captures==2,"Gallery blocked the screenshot swipe")
tryCapture{ges="swipe",distance=50,time=6}
tryCapture{ges="two_finger_tap",span=50,time=8}
assert(captures==2,"Short gestures should not take screenshots")
gesture("swipe",99)
assert(shown.index==1)
gesture("tap",1)
assert(shown.index==3)
refresh=nil
gesture("tap",99)
assert(shown.index==1 and refresh=="full")
gesture("hold",50)
assert(#popup.buttons==4 and #popup.buttons[1]==2 and plugin.cfg.image_style=="ordered")
local boxes = {}
local fake = {getButtonById=function(_,id)
    local box = {dimen={w=90,h=70}, {getSize=function() return {w=32,h=15} end,paintTo=function() end}}
    boxes[id]=box
    return {label_container=box}
end}
require("protichhobi/previews")(fake,plugin,require("protichhobi/config").options.image_style)
for id,box in pairs(boxes) do
    local tile = BB.new(100,80,BB.TYPE_BB8)
    tile:fill(BB.COLOR_WHITE)
    box:paintTo(tile,5,5)
    assert(BB.tostring(tile):byte(100*74+90)==(id=="ordered" and 0 or 255))
    tile:free()
end
press("Natural")
assert(plugin.cfg.image_style=="natural")
gesture("tap",50)
press("Settings")
local version = assert(io.open("VERSION","r"))
assert(popup.title=="Album settings  ·  v"..version:read("*l"))
version:close()
press("Photos ·")
press("5")
assert(plugin.cfg.photo_count==5)
press("Back")
cancel=true
press("Sync now")
assert(popup.text=="Sync cancelled." and shown.index==1)
online=false
gesture("tap",95)
gesture("tap",50)
press("Exit gallery")
assert(not shown)
open()
assert(shown.index==2 and plugin.cfg.image_style=="natural")
gesture("tap",50)
press("Settings")
press("Clear downloaded photos")
popup.ok_callback()
assert(not shown and not plugin.cache:manifest())
assert(os.remove(dir.."/protichhobi.json"))
assert(lfs.rmdir(dir.."/cache/protichhobi"))
assert(lfs.rmdir(dir.."/cache"))
assert(lfs.rmdir(dir))
print("ok","KOReader gallery interaction and offline session")
