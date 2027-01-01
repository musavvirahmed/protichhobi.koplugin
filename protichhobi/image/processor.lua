local ffi = require("ffi")
local floor, min, max = math.floor, math.min, math.max
local Processor = {}

function Processor.crop(sw, sh, width, height)
    local ratio = min(sw / width, sh / height)
    local w = min(sw, max(1, floor(width * ratio + 0.5)))
    local h = min(sh, max(1, floor(height * ratio + 0.5)))
    return floor((sw-w)/2), floor((sh-h)/2), w, h
end

-- Keep KOReader buffers out of the cache. Persist tightly packed, unrotated Y8.
function Processor.resize(source, width, height)
    local BB = require("ffi/blitbuffer")
    local renderer = require("ui/renderimage")
    local x,y,w,h = Processor.crop(source:getWidth(), source:getHeight(), width, height)
    local gray = BB.new(w,h,BB.TYPE_BB8)
    gray:blitFrom(source,0,0,x,y,w,h)
    source:free()
    local scaled = assert(renderer:scaleBlitBuffer(gray,width,height), "Could not resize photo.")
    local output = BB.new(width,height,BB.TYPE_BB8)
    output:blitFrom(scaled)
    scaled:free()
    local bytes = BB.tostring(output)
    output:free()
    assert(#bytes==width*height)
    return bytes
end

function Processor.decode(data, width, height)
    local renderer = require("ui/renderimage")
    local source = renderer:renderImageData(data,#data,false)
    assert(source, "Could not decode photo.")
    return Processor.resize(source, width, height)
end

-- Limit endpoint movement so a foggy landscape doesn't turn into black ink.
local function toneMap(src, n, style)
    local hist = ffi.new("int[256]")
    for i=0,n-1 do
        local v = src[i]
        hist[v] = hist[v]+1
    end
    local low, high, a, b = 0, 255, 0, 0
    while low<28 and a+hist[low]<n*0.008 do
        a,low = a+hist[low],low+1
    end
    while high>227 and b+hist[high]<n*0.008 do
        b,high = b+hist[high],high-1
    end
    local lut = ffi.new("float[256]")
    for i=0,255 do
        local t = min(1,max(0,(i-low)/(high-low)))
        lut[i] = 255*t^(style=="newsprint" and 0.85 or 0.94)
    end
    return lut
end

local bayer = {}
for y=0,7 do
    for x=0,7 do
        local rank = 0
        for bit=0,2 do
            local a,b = floor(x/2^bit)%2,floor(y/2^bit)%2
            rank = rank*4 + 2*((a+b)%2)+b
        end
        bayer[8*y+x] = (rank+0.5)/64
    end
end

-- Serpentine Floyd–Steinberg. Two padded scanlines avoid a full error plane.
local function diffuse(src, dst, width, height, lut, step)
    local row = ffi.new("float[?]",width+2)
    local below = ffi.new("float[?]",width+2)
    for y=0,height-1 do
        local start, last, dir = 1,width,1
        if y%2==1 then start,last,dir = width,1,-1 end
        for x=start,last,dir do
            local i = y*width+x-1
            local v = min(255,max(0,lut[src[i]]+row[x]))
            local q = floor(v/step+0.5)*step
            dst[i] = q
            local err = (v-q)/16
            row[x+dir] = row[x+dir]+err*7
            below[x-dir] = below[x-dir]+err*3
            below[x] = below[x]+err*5
            below[x+dir] = below[x+dir]+err
        end
        row,below = below,row
        ffi.fill(below,(width+2)*ffi.sizeof("float"))
    end
end

function Processor.apply(bytes, width, height, style)
    local n = width*height
    assert(#bytes==n and n>0)
    local src = ffi.cast("const uint8_t*",bytes)
    local dst = ffi.new("uint8_t[?]",n)
    local lut = toneMap(src,n,style)
    if style=="newsprint" or style=="photographic" then
        diffuse(src,dst,width,height,lut,style=="newsprint" and 255 or 17)
    elseif style=="ordered" then
        for y=0,height-1 do
            for x=0,width-1 do
                local i = y*width+x
                dst[i] = floor(lut[src[i]]/255+bayer[(y%8)*8+x%8])*255
            end
        end
    else
        for i=0,n-1 do dst[i] = floor(lut[src[i]]+0.5) end
    end
    return ffi.string(dst,n)
end

return Processor
