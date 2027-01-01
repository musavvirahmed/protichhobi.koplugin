-- Decorate only the labels inside this dialog. KOReader keeps ownership of
-- hit testing, font sizing, button feedback and dismissal.
local ffi = require("ffi")
local BB = require("ffi/blitbuffer")
local Processor = require("protichhobi/image/processor")
local floor = math.floor

local function thumbnail(bytes,m,w,h)
    local x,y,cw,ch = Processor.crop(m.w,m.h,w,h)
    local src = ffi.cast("const uint8_t*",bytes)
    local dst = ffi.new("uint8_t[?]",w*h)
    local cols = {}
    for i=0,w-1 do cols[i]=x+floor((i+0.5)*cw/w) end
    for j=0,h-1 do
        local start = (y+floor((j+0.5)*ch/h))*m.w
        for i=0,w-1 do dst[j*w+i]=src[start+cols[i]] end
    end
    return ffi.string(dst,w*h)
end

local function decorate(box,gray,w,h,style,selected)
    local pixels = Processor.apply(gray,w,h,style)
    local image = BB.fromstring(w,h,BB.TYPE_BB8,pixels)
    function box:paintTo(bb,x,y)
        local d = self.dimen
        local label = self[1]
        local size = label:getSize()
        bb:blitFrom(image,x+floor((d.w-w)/2),y,0,0,w,h)
        local top = y+h
        label:paintTo(bb,x+floor((d.w-size.w)/2),top+floor((d.h-h-size.h)/2))
        if selected then bb:invertRect(x,top,d.w,d.h-h) end
    end
end

return function(dialog,owner,styles)
    local m = owner.manifest
    local entry = m.items[owner.gallery.index]
    local bytes = owner.cache.read(owner.cache.dir..entry.slot..".gray")
    if not bytes or #bytes~=m.w*m.h then return end
    local boxes,w,h = {},math.huge,math.huge
    for i,pair in ipairs(styles) do
        local button = dialog:getButtonById(pair[1])
        local box = button and button.label_container
        if not box or not box[1] then return end
        boxes[i]=box
        w = math.min(w,box.dimen.w)
        h = math.min(h,box.dimen.h-box[1]:getSize().h-8)
    end
    if w<16 or h<16 then return end
    local gray = thumbnail(bytes,m,w,h)
    for i,pair in ipairs(styles) do
        decorate(boxes[i],gray,w,h,pair[1],owner.cfg.image_style==pair[1])
    end
end
