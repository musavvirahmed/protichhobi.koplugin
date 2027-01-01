local json = require("rapidjson")
local lfs = require("libs/libkoreader-lfs")
local Processor = require("protichhobi/image/processor")
local Cache = {}
Cache.__index = Cache

function Cache.new(directory)
    if not lfs.attributes(directory) then assert(lfs.mkdir(directory),"Cannot create photo cache.") end
    return setmetatable({dir=directory.."/"},Cache)
end

function Cache.read(path)
    local f = io.open(path,"rb")
    if not f then return end
    local bytes = f:read("*a")
    f:close()
    return bytes
end

function Cache.write(path, data)
    local tmp = path..".tmp"
    local f = assert(io.open(tmp,"wb"),"Could not open file for writing.")
    local wrote = f:write(data)
    local closed = f:close()
    assert(wrote and closed and os.rename(tmp,path),"Could not save file. Check free space.")
end

function Cache:manifest()
    local raw = self.read(self.dir.."gallery.json")
    local m = raw and json.decode(raw)
    if type(m)=="table" and type(m.items)=="table" and type(m.seen)=="table"
        and type(m.w)=="number" and type(m.h)=="number" and type(m.time)=="number"
        and m.w>0 and m.h>0 and m.w*m.h<=16000000 then
        for _,item in ipairs(m.items) do
            if type(item)~="table" or type(item.slot)~="string" or not item.slot:match("^%d+$")
                or type(item.id)~="string" then return end
        end
        return m
    end
end

function Cache:cleanup()
    local old = self:manifest()
    -- A read failure doesn't mean every slot has been abandoned.
    if old or not lfs.attributes(self.dir.."gallery.json") then self:sweep(old) end
    return old
end

-- Delete only plugin-owned files after the committed manifest is known.
function Cache:sweep(m)
    local live = {}
    if m then
        for _,item in ipairs(m.items) do live[item.slot]=true end
    end
    for name in lfs.dir(self.dir) do
        local slot = name:match("^(%d+)%.gray$") or name:match("^(%d+)%.ink$")
        if (slot and not live[slot]) or name:match("^%d+%.%a+%.tmp$") or name=="gallery.json.tmp" then
            assert(os.remove(self.dir..name),"Could not clean the photo cache.")
        end
    end
end

function Cache:commit(m)
    if m then
        self.write(self.dir.."gallery.json",assert(json.encode(m)))
    elseif lfs.attributes(self.dir.."gallery.json") then
        assert(os.remove(self.dir.."gallery.json"))
    end
    self:sweep(m)
end

function Cache:prepare(slot,gray,w,h,style)
    local ink = Processor.apply(gray,w,h,style)
    self.write(self.dir..slot..".ink",style.."\n"..ink)
    return ink
end

function Cache:pixels(m, index, w, h, style)
    local slot = m.items[index].slot
    local resize = m.w~=w or m.h~=h
    if not resize then
        local ink = self.read(self.dir..slot..".ink")
        if ink and #ink==w*h+#style+1 and ink:sub(1,#style+1)==style.."\n" then
            return ink:sub(#style+2)
        end
    end
    local gray = self.read(self.dir..slot..".gray")
    assert(gray and #gray==m.w*m.h,"Photo is missing. Sync again to repair the cache.")
    if resize then
        local BB = require("ffi/blitbuffer")
        gray = Processor.resize(BB.fromstring(m.w,m.h,BB.TYPE_BB8,gray),w,h)
        return Processor.apply(gray,w,h,style)
    end
    return self:prepare(slot,gray,w,h,style)
end

return Cache
