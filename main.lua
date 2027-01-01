-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright 2027 Musavvir Ahmed (@musavvirahmed)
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

local previews = require("protichhobi/previews")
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

local function dialog(title, rows, owner)
    local widget
    local buttons = {}
    for i,row in ipairs(rows) do
        buttons[i] = {}
        for j,cell in ipairs(type(row[1])=="table" and row or {row}) do
            local action = cell[2]
            buttons[i][j] = {
                text=cell[1], id=cell.id, height=cell.height, font_bold=cell.bold or false,
                font_size=cell.id and 18 or 20, align="center",
                callback=function()
                    UIManager:close(widget)
                    if action then action() end
                end,
            }
        end
    end
    widget = ButtonDialog:new{title=title,buttons=buttons,width_factor=0.84,
        use_info_style=false,title_align="center"}
    if owner and owner.gallery and widget.getButtonById then
        previews(widget,owner,Config.options.image_style)
    end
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
    local actions = {
        {text="Cancel",callback=function() UIManager:close(input) end},
        {text="Clear",callback=function() input:setInputText("") end},
    }
    if Device.hasClipboard and Device:hasClipboard() then
        actions[#actions+1] = {text="Paste",callback=function()
            input:setInputText(Device.input.getClipboardText() or "")
        end}
    end
    actions[#actions+1] = {text="Save",is_enter_default=true,callback=function()
        local url = Config.link(input:getInputText())
        if not url then return notice("Enter just the album code or a Google Photos share link.") end
        if not self:save("album_url",url) then return end
        UIManager:close(input)
        if self.gallery and self.manifest.album~=sha256(url) then self.gallery:onClose() end
        self:controls()
    end}
    input = InputDialog:new{
        title="Google Photos album",
        description="Type only the code after photos.app.goo.gl/ or paste the full link.",
        input=Config.editable(self.cfg.album_url),
        input_hint="Album code",
        buttons={actions},
    }
    UIManager:show(input)
    input:onShowKeyboard()
end

local labels = {
    image_style="Image style", photo_count="Photos", selection="Selection", sync_mode="Sync",
}

function Plugin:choose(key)
    if key=="image_style" then return self:controls() end
    local rows = {}
    for _,pair in ipairs(Config.options[key]) do
        local value = pair[1]
        rows[#rows+1] = {(self.cfg[key]==value and "✓ " or "")..pair[2], function()
            if not self:save(key,value) then return end
            self:settings()
        end}
    end
    rows[#rows+1] = {"Back",function() self:settings() end}
    dialog(labels[key],rows)
end

function Plugin:controls()
    local title = "Protichhobi"
    local rows = {{},{}}
    local height
    if self.gallery then
        title = title..string.format("    %02d / %02d",self.gallery.index,#self.manifest.items)
        height = math.floor(math.min(Screen:getWidth(),Screen:getHeight())*0.215)
    end
    for i,pair in ipairs(Config.options.image_style) do
        local style = pair[1]
        local active = self.cfg.image_style==style
        local row = rows[math.ceil(i/2)]
        row[#row+1] = {(active and "✓ " or "")..pair[2],function()
            if not self:save("image_style",style) then return end
            if self.gallery then self:display(self.gallery.index) else self:controls() end
        end, id=style, height=height, bold=active}
    end
    rows[3] = {{"Sync now",function() self:sync() end,bold=true},
               {"Settings",function() self:settings() end}}
    if self.gallery then
        rows[4] = {{"Back to photo"},{"Exit gallery",function() self.gallery:onClose() end}}
    else
        rows[4] = {{"Change album",function() self:editAlbum() end},{"Close"}}
    end
    dialog(title,rows,self)
end

function Plugin:settings()
    local rows = {{"Change album link",function() self:editAlbum() end}}
    for _,key in ipairs({"selection","photo_count","sync_mode"}) do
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
    rows[#rows+1] = {"Back",function() self:controls() end,bold=true}
    local version = Cache.read(self.path.."/VERSION")
    local suffix = version and version:match("^%s*([%w%.%-]+)%s*$")
    dialog("Album settings"..(suffix and "  ·  v"..suffix or ""),rows)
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
