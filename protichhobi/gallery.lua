local BB = require("ffi/blitbuffer")
local Device = require("device")
local Geom = require("ui/geometry")
local InputContainer = require("ui/widget/container/inputcontainer")
local UIManager = require("ui/uimanager")
local Screen = Device.screen

local Gallery = InputContainer:extend{
    covers_fullscreen=true,
    stop_events_propagation=true,
}

function Gallery:init()
    self.dimen = Geom:new{x=0,y=0,w=Screen:getWidth(),h=Screen:getHeight()}
    if Device:hasKeys() then
        self.key_events = {Close={{Device.input.group.Back}}}
    end
end

function Gallery:load(index)
    local d, owner = self.dimen, self.owner
    local pixels = owner.cache:pixels(owner.manifest,index,d.w,d.h,owner.cfg.image_style)
    local nextImage = BB.fromstring(d.w,d.h,BB.TYPE_BB8,pixels)
    if self.image then self.image:free() end
    self.image, self.index = nextImage,index
    owner.last = owner.manifest.items[index].id
end

function Gallery:paintTo(bb,x,y)
    -- Bypass ImageWidget's automatic second dithering pass.
    bb:blitFrom(self.image,x,y,0,0,self.dimen.w,self.dimen.h)
end

function Gallery:onGesture(ges)
    -- Let KOReader's active screenshot widget check the diagonal and rate.
    if (ges.ges=="two_finger_tap" or ges.ges=="swipe") and (ges.distance or ges.span) then
        return false
    end
    local owner = self.owner
    if ges.ges=="hold" then
        owner:choose("image_style")
    elseif ges.ges=="tap" then
        local x = ges.pos.x/self.dimen.w
        if x>=0.30 and x<=0.70 then
            owner:controls()
        else
            local delta = x<0.30 and -1 or 1
            local index = (self.index-1+delta)%#owner.manifest.items+1
            if index~=self.index then owner:display(index) end
        end
    end
    return true
end

function Gallery:onClose()
    UIManager:close(self,"full")
    return true
end

function Gallery:onCloseWidget()
    if self.image then self.image:free() end
    local owner = self.owner
    owner.gallery = nil
    if owner.last then
        pcall(owner.cache.write,owner.cache.dir.."position",owner.last)
    end
end

return Gallery
