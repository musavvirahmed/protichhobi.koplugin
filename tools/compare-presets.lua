-- Diagnostic target, generated entirely from luminance values. Optionally read
-- an already decoded 384 x 288 raw Y8 frame from a local development machine.
local processor = require("protichhobi/image/processor")
local options = require("protichhobi/config").options.image_style
local mime = require("mime")
local w,h = 384,288
local function target(x,y)
    local v = 78+156*y/h
    if (x-252)^2+(y-79)^2<38^2 then v=247 end
    for i=1,4 do
        local ridge = 91+30*i+21*math.cos(0.026*x+i)+8*math.sin(0.054*x+i*4)
            +4*math.cos(0.16*x)+1.4*math.sin(0.57*x)
        if y>ridge then
            v=190-i*38+(y-ridge)*0.45+13*math.cos(0.063*x+0.07*y+i)
        end
    end
    if y>=244 then v=x*255/(w-1) end
    if y>=266 then v=math.floor(x/24)*17 end
    return string.char(math.floor(v))
end

local data
if arg[1] then
    local f=assert(io.open(arg[1],"rb"))
    data=f:read("*a")
    f:close()
else
    local pixels={}
    for y=0,h-1 do
        for x=0,w-1 do pixels[#pixels+1]=target(x,y) end
    end
    data=table.concat(pixels)
end
assert(#data==w*h)
print([[<!doctype html><meta charset="UTF-8"><meta name="viewport" content="width=device-width">
<title>Protichhobi · Print study</title>
<style>
body{margin:4vw auto;max-width:800px;background:#f9f8f3;color:#20231f;font:16px system-ui;padding:0 12px}
h1{font:42px Georgia,serif;margin:10px 0}
header{border-top:2px solid;padding:18px 0}
small{letter-spacing:.14em;font:13px monospace;color:#555}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,384px),1fr));gap:26px 16px}
canvas{display:block;width:100%;max-width:384px;image-rendering:pixelated}
figure{margin:0}figcaption{margin-top:8px}p{line-height:1.55}
</style>
<header><small>PROTICHHOBI &nbsp; / &nbsp; 01</small><h1>Four ways to print light</h1>
<p>Compare texture in the sky, detail along the ridges and separation in the shadows.
The strips show a continuous gradient and 16 gray steps.</p></header><main>]])
local labels={"Two tones · error diffusion","16 tones · error diffusion","Two tones · 8 × 8 matrix","Continuous grayscale"}
for i,opt in ipairs(options) do
    local img=processor.apply(data,w,h,opt[1])
    print('<figure><canvas width="384" height="288" data-img="'..mime.b64(img)..'"></canvas>')
    print('<figcaption><b>'..opt[2]..'</b><br>'..labels[i]..'</figcaption></figure>')
end
print([[</main><p>These are the plugin’s output pixels. A physical e-ink panel may reproduce tones differently.</p>
<script>
for(const canvas of document.querySelectorAll("canvas")){
 const ctx=canvas.getContext("2d"), frame=ctx.createImageData(384,288), raw=atob(canvas.dataset.img)
 for(let i=0;i<raw.length;i++){
  const p=4*i
  frame.data[p]=frame.data[p+1]=frame.data[p+2]=raw.charCodeAt(i)
  frame.data[p+3]=255
 }
 ctx.putImageData(frame,0,0)
}
</script>]])
