local json = require("rapidjson")
local lfs = require("lfs")
package.loaded["libs/libkoreader-lfs"] = lfs
local Photos = require("protichhobi/providers/googlephotos")
local Client = require("protichhobi/network/client")
local Processor = require("protichhobi/image/processor")
local Sync = require("protichhobi/storage/sync")
local Cache = require("protichhobi/storage/cache")
local Config = require("protichhobi/config")
local fixture = require("tests/fixtures/album")
local cfg = Config.parse{album_url=fixture.link}
local count = 0

local function test(name, fn)
    fn()
    count = count+1
    print("ok",name)
end

test("valid settings and allowed origins",function()
    assert(cfg.photo_count==10 and cfg.sync_mode=="manual")
    assert(not pcall(Config.parse,{photo_count=-1}))
    assert(not pcall(Config.parse,{image_style="bogus"}))
    assert(Client.album("https://photos.app.goo.gl/short"))
    assert(not Client.album("https://photos.app.goo.gl.example.org/short"))
    assert(not Client.album("http://photos.google.com/share/abc"))
    assert(not Client.image("https://lh3.googleusercontent.com@other.test/path"))
    assert(Client.matches("photos.google.com",{"*.google.com"}))
    assert(not Client.matches("photos.app.goo.gl",{"*.goo.gl"}))
end)

test("short code entry preserves case, pasted links and existing preferences",function()
    local link = "https://photos.app.goo.gl/AbC-123_x"
    assert(Config.link("  AbC-123_x  ")==link)
    assert(Config.link("photos.app.goo.gl/AbC-123_x")==link)
    assert(Config.editable(link)=="AbC-123_x")
    assert(Config.link(fixture.link)==fixture.link)
    assert(not Config.link("https://example.com/album"))
    assert(not Config.link("  ") and not Config.link("a b"))
    assert(Config.parse({}).image_style=="ordered")
    assert(Config.parse({image_style="newsprint"}).image_style=="newsprint")
end)

test("empty, malformed, incomplete and duplicate listings",function()
    local function list(html)
        return Photos.list(fixture.link,function() return html,fixture.link end)
    end
    assert(#list(fixture.html({}))==0)
    assert(not pcall(list,"<html>Please sign in</html>"))
    assert(not pcall(list,fixture.html({"a"},2)))
    assert(not pcall(list,fixture.html({"a","a"})))
    assert(not pcall(list,fixture.html({"a"}):gsub("lh3","www")))
end)

test("cursor pagination and count verification",function()
    local function fetch(url,body)
        if not body then return fixture.html({"a"},2,"next"),fixture.link end
        assert(body:match("^f%.req=") and url:find("snAcKc"))
        local page = json.encode({json.null,fixture.rows({"b"}),json.null})
        return ")]}'\n"..json.encode({{"wrb.fr","snAcKc",page}}).."\n"
    end
    local items = Photos.list(fixture.link,fetch)
    assert(#items==2 and items[2].id=="b")
end)

test("interrupted pagination never returns a partial gallery",function()
    local function fetch(_,body)
        if body then return "incomplete response" end
        return fixture.html({"a"},2,"next"),fixture.link
    end
    assert(not pcall(Photos.list,fixture.link,fetch))
end)

test("only photos enter a mixed gallery and video-only sync fails safely",function()
    local function list(ids)
        local html=fixture.html(ids)
        local row=fixture.rows({"a"})[1]
        local encoded=json.encode(row)
        local pos=assert(html:find(encoded,1,true))
        row[#row+1]={["76647426"]={1}}
        html=html:sub(1,pos-1)..json.encode(row)..html:sub(pos+#encoded)
        return Photos.list(fixture.link,function() return html,fixture.link end)
    end
    local items=list({"a","b"})
    assert(#items==1 and items[1].id=="b")
    assert(not pcall(list,{"a"}))
end)

test("selection, ties, limits and discovery history",function()
    for _,opt in ipairs(Config.options.selection) do
        local items = Photos.list(fixture.link,function()
            return fixture.html({"a","b","c","d","e","f"})
        end)
        local selected,seen = Sync.select(items,{selection=opt[1],photo_count=5},{a=1},2)
        assert(seen.a==1 and seen.f==2 and #selected==5)
        local first = ({album_order="a",taken="f",discovered="b"})[opt[1]]
        if first then assert(first==selected[1].id) end
        local unique = {}
        for _,item in ipairs(selected) do assert(not unique[item.id]) unique[item.id]=true end
    end
end)

test("aspect-preserving crop",function()
    local x,y,w,h = Processor.crop(600,400,300,400)
    assert(x==150 and y==0 and w==300 and h==400)
    x,y,w,h = Processor.crop(400,600,400,300)
    assert(x==0 and y==150 and w==400 and h==300)
end)

test("four deterministic palettes, highlights and shadows",function()
    local ramp = {}
    for i=0,255 do ramp[#ramp+1]=string.char(i) end
    local data = table.concat(ramp):rep(16)
    for _,opt in ipairs(Config.options.image_style) do
        local style = opt[1]
        local out = Processor.apply(data,256,16,style)
        assert(#out==#data and out==Processor.apply(data,256,16,style))
        assert(out:byte(1)==0 and out:byte(256)==255)
        for i=1,#data do
            local v=out:byte(i)
            if style=="newsprint" or style=="ordered" then assert(v==0 or v==255)
            elseif style=="photographic" then assert(v%17==0) end
        end
    end
    assert(not pcall(Processor.apply,"",100,100,"ordered"))
end)

test("offline viewing, interrupted sync, reuse, removal and clear",function()
    local dir = os.tmpname()
    os.remove(dir)
    local cache = Cache.new(dir)
    local downloads,ids,fail = 0,{"a","b"},false
    local function fetch(url)
        if url==fixture.link then return fixture.html(ids),url end
        downloads=downloads+1
        if fail and url:find("/d=") then error("Interrupted") end
        return "\255\216"..url:match("/pw/(%a)=")
    end
    local function stage()
        return Sync.stage(cache,cfg,"test",8,8,fetch,function(data)
            return data:sub(3):rep(64)
        end)
    end
    cache:commit(stage())
    assert(downloads==2)
    local m = cache:manifest()
    local original = cache:pixels(m,1,8,8,"natural")
    cache:commit(stage())
    assert(downloads==2)
    ids,fail = {"b","c","d"},true
    assert(not pcall(stage))
    assert(cache:manifest().items[1].id=="a")
    assert(cache:pixels(cache:manifest(),1,8,8,"natural")==original)
    fail=false
    cache:commit(stage())
    assert(not lfs.attributes(cache.dir..m.items[1].slot..".gray"))
    assert(cache:manifest().items[1].id=="b" and #cache:manifest().items==3)
    cache:commit(nil)
    assert(not cache:manifest())
    assert(lfs.rmdir(dir))
end)
print(count.." tests passed")
