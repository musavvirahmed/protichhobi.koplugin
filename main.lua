local WidgetContainer = require("ui/widget/container/widgetcontainer")
local UIManager = require("ui/uimanager")
local Device = require("device")
local DataStorage = require("datastorage")
local NetworkMgr = require("ui/network/manager")
local Trapper = require("ui/trapper")
local ButtonDialog = require("ui/widget/buttondialog")
local InfoMessage = require("ui/widget/infomessage")
local ConfirmBox = require("ui/widget/confirmbox")
local InputDialog = require("ui/widget/inputdialog")
local json = require("rapidjson")
local sha256 = require("ffi/sha2").sha256
local Gallery = require("protichhobi/gallery")
local Config = require("protichhobi/config")
local Cache = require("protichhobi/storage/cache")
local Sync = require("protichhobi/storage/sync")
local Client = require("protichhobi/network/client")

local Plugin = WidgetContainer:extend{name="protichhobi"}
local Screen = Device.screen
local configPath = DataStorage:getSettingsDir().."/protichhobi.json"

local function notice(text)
    UIManager:show(InfoMessage:new{text=text})
end

-- Don't expose request parameters or the album token in errors.
local function explain(err)
    local message = tostring(err):match("protichhobi/[%w/]+%.lua:%d+: (.*)")
    if message and not message:find("https?://") then return message end
    return "Could not complete the operation. Check your settings and free space."
end

local function dialog(title, rows)
    local widget
    local buttons = {}
    for i,row in ipairs(rows) do
        local action = row[2]
        buttons[i] = {{text=row[1],callback=function()
            UIManager:close(widget)
            if action then action() end
        end}}
    end
    widget = ButtonDialog:new{title=title,buttons=buttons}
    UIManager:show(widget)
end

function Plugin:init()
    self.ui.menu:registerToMainMenu(self)
end

function Plugin:addToMainMenu(items)
    items.protichhobi = {text="Protichhobi",sorting_hint="tools",callback=function()
        UIManager:nextTick(function() self:launch() end)
    end}
end

function Plugin:launch()
    local ok,err = pcall(function()
        local raw = Cache.read(configPath)
        if raw then
            self.cfg = Config.parse(json.decode(raw))
        else
            self.cfg = Config.parse({})
        end
        self.cache = Cache.new(DataStorage:getDataDir().."/cache/protichhobi")
        self.last = Cache.read(self.cache.dir.."position")
        self.manifest = self.cache:cleanup()
    end)
    if not ok then return notice(explain(err)) end
    if self.cfg.album_url=="" then return self:editAlbum() end
    local m = self.manifest
    if not m or m.album~=sha256(self.cfg.album_url) or #m.items==0 then
        return self:controls()
    end
    self:display()
    local mode = self.cfg.sync_mode
    if mode=="launch" or (mode=="daily" and os.time()-m.time>=86400) then
        if NetworkMgr:isConnected() then
            UIManager:nextTick(function() if self.gallery then self:sync() end end)
        end
    end
end

function Plugin:display(index)
    local m = self.manifest
    if not index then
        index = 1
        for i,item in ipairs(m.items) do
            if item.id==self.last then index=i end
        end
    end
    local gallery = self.gallery or Gallery:new{owner=self}
    local ok,err = pcall(gallery.load,gallery,index)
    if not ok then
        if not self.gallery then self:controls() end
        return notice(explain(err))
    end
    if self.gallery then
        UIManager:setDirty(gallery,"full")
    else
        self.gallery = gallery
        UIManager:show(gallery,"full")
    end
end

function Plugin:save(key,value)
    local old = self.cfg[key]
    self.cfg[key] = value
    local ok,err = pcall(Cache.write,configPath,json.encode(self.cfg,{pretty=true}))
    if ok then return true end
    self.cfg[key] = old
    notice(explain(err))
    return false
end

function Plugin:editAlbum()
    local input
    input = InputDialog:new{
        title="Google Photos shared album",
        input=self.cfg.album_url,
        input_hint="https://photos.app.goo.gl/…",
        buttons={{
            {text="Cancel",callback=function() UIManager:close(input) end},
            {text="Save",is_enter_default=true,callback=function()
                local url = input:getInputText():match("^%s*(.-)%s*$")
                if not Client.album(url) then return notice("Enter a Google Photos shared album link.") end
                if not self:save("album_url",url) then return end
                UIManager:close(input)
                if self.gallery and self.manifest.album~=sha256(url) then self.gallery:onClose() end
                self:controls()
            end},
        }},
    }
    UIManager:show(input)
    input:onShowKeyboard()
end

local labels = {
    image_style="Image style", photo_count="Photos", selection="Selection", sync_mode="Sync",
}

function Plugin:choose(key)
    local rows = {}
    for _,pair in ipairs(Config.options[key]) do
        local value = pair[1]
        rows[#rows+1] = {(self.cfg[key]==value and "✓ " or "")..pair[2], function()
            if not self:save(key,value) then return end
            if key=="image_style" and self.gallery then self:display(self.gallery.index)
            else self:controls() end
        end}
    end
    rows[#rows+1] = {"Back",function() self:controls() end}
    dialog(labels[key],rows)
end

function Plugin:controls()
    local rows = {
        {"Sync now",function() self:sync() end},
        {"Change album link",function() self:editAlbum() end},
    }
    for _,key in ipairs({"image_style","selection","photo_count","sync_mode"}) do
        for _,pair in ipairs(Config.options[key]) do
            if pair[1]==self.cfg[key] then
                rows[#rows+1] = {labels[key].." · "..pair[2],function() self:choose(key) end}
            end
        end
    end
    if self.manifest then
        rows[#rows+1] = {"Clear downloaded photos",function()
            UIManager:show(ConfirmBox:new{
                text="Remove the local gallery? Your shared album and settings will be kept.",
                ok_text="Clear",ok_callback=function() self:publish(nil) end,
            })
        end}
    end
    if self.gallery then
        rows[#rows+1] = {"Return to photo"}
        rows[#rows+1] = {"Exit gallery",function() self.gallery:onClose() end}
    else
        rows[#rows+1] = {"Close"}
    end
    dialog("Protichhobi",rows)
end

function Plugin:publish(m)
    local ok,err = pcall(self.cache.commit,self.cache,m)
    if not ok then return notice(explain(err)) end
    if self.gallery then self.gallery:onClose() end
    self.manifest = m
    if m then
        self:display()
    else
        os.remove(self.cache.dir.."position")
        self.last = nil
        notice("Downloaded photos cleared.")
    end
end

function Plugin:sync()
    if self.busy then return end
    NetworkMgr:runWhenConnected(function()
        if self.busy then return end
        self.busy = true
        local cfg,cache = self.cfg,self.cache
        local w,h = Screen:getWidth(),Screen:getHeight()
        local function fetch(url,body) return Client.fetch(self.path,url,body) end
        local function task()
            math.randomseed(os.time())
            local ok,result = pcall(Sync.stage,cache,cfg,sha256(cfg.album_url),w,h,fetch)
            if ok then return result end
            return nil,explain(result)
        end
        Trapper:wrap(function()
            local ran,done,m,err = pcall(Trapper.dismissableRunInSubprocess,Trapper,task,
                "Syncing photos…\nTap to cancel.")
            self.busy = false
            if not ran or not done or not m then
                pcall(cache.cleanup,cache)
                if ran and not done then return notice("Sync cancelled.") end
                return notice(err or "Sync failed. Check your network and try again.")
            end
            if #m.items==0 then
                UIManager:show(ConfirmBox:new{
                    text="The shared album is empty. Clear downloaded photos?",
                    ok_text="Clear",ok_callback=function() self:publish(nil) end,
                })
            else
                self:publish(m)
            end
        end)
    end)
end

return Plugin
