local Photos = require("protichhobi/providers/googlephotos")
local Processor = require("protichhobi/image/processor")
local lfs = require("libs/libkoreader-lfs")
local Sync = {}

function Sync.select(items, cfg, previous, now)
    local seen = {}
    for i,item in ipairs(items) do
        seen[item.id] = previous[item.id] or now
        item.order = i
    end
    if cfg.selection=="random" then
        for i=#items,2,-1 do
            local j = math.random(i)
            items[i],items[j] = items[j],items[i]
        end
    elseif cfg.selection~="album_order" then
        local function key(item)
            if cfg.selection=="taken" then return item.taken end
            return seen[item.id]
        end
        table.sort(items,function(a,b)
            if key(a)==key(b) then return a.order<b.order end
            return key(a)>key(b)
        end)
    end
    local selected = {}
    for i=1,math.min(#items,cfg.photo_count) do selected[i]=items[i] end
    return selected,seen
end

-- Only stage new slots here. The UI process publishes the manifest on success.
function Sync.stage(cache, cfg, album, w, h, fetch, decode)
    local old = cache:cleanup()
    local reusable, previous, reserved = {}, {}, {}
    if old then
        for _,item in ipairs(old.items) do reserved[item.slot]=true end
        if old.album==album then
            previous = old.seen
            if old.w==w and old.h==h then
                for _,item in ipairs(old.items) do reusable[item.id]=item end
            end
        end
    end
    local now = os.time()
    local chosen,seen = Sync.select(Photos.list(cfg.album_url,fetch),cfg,previous,now)
    local result = {album=album, w=w, h=h, time=now, seen=seen, items={}}
    local nextSlot = 1
    for i,photo in ipairs(chosen) do
        local entry = reusable[photo.id]
        if not entry or entry.revision~=photo.revision or
            lfs.attributes(cache.dir..entry.slot..".gray","size")~=w*h then
            while reserved[tostring(nextSlot)] or lfs.attributes(cache.dir..nextSlot..".gray") do
                nextSlot=nextSlot+1
            end
            local slot = tostring(nextSlot)
            nextSlot = nextSlot+1
            local jpeg = Photos.download(photo,w,h,fetch)
            local gray = (decode or Processor.decode)(jpeg,w,h)
            cache.write(cache.dir..slot..".gray",gray)
            cache:prepare(slot,gray,w,h,cfg.image_style)
            entry = {id=photo.id,revision=photo.revision,slot=slot}
        end
        result.items[i]=entry
        collectgarbage("collect")
    end
    return result
end

return Sync
