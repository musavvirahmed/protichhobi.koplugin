local json = require("rapidjson")
local Client = require("protichhobi/network/client")
local Photos = {}
local invalid = "Could not read the complete album. Check link sharing or update Protichhobi."

-- Only decode the JSON data array. Never evaluate scripts in the share page.
function Photos.first(html)
    for raw in html:gmatch("AF_initDataCallback%(%s*{[^<]-data:%s*(%[.-%])%s*,%s*sideChannel:") do
        local data = json.decode(raw)
        if type(data)=="table" and type(data[4])=="table" and type(data[4][22])=="number" then
            return data, data[4][22]
        end
    end
    error(invalid)
end

local function more(fetch, url, html, cursor, page)
    local id = url:match("/share/([%w_-]+)")
    local key = url:match("[?&]key=([%w_-]+)")
    local sid = html:match('"FdrFJe":"(%-?%d+)"')
    local build = html:match("boq_photosuiserver_[%w_.]+")
    assert(id and key and sid and build, invalid)
    local args = json.encode({id, cursor, json.null, key})
    local payload = json.encode({{{"snAcKc", args, json.null, "generic"}}})
    local endpoint = "https://photos.google.com/_/PhotosUi/data/batchexecute?rpcids=snAcKc"
        .."&source-path=%2Fshare%2F"..id.."&f.sid="..sid.."&bl="..build
        .."&hl=en-US&soc-app=165&soc-platform=1&soc-device=1&_reqid="..(page*100000).."&rt=c"
    local result = fetch(endpoint, "f.req="..require("socket.url").escape(payload))
    for line in result:gmatch("[^\r\n]+") do
        if line:find('[[\"wrb.fr\"',1,true) then
            for _, item in ipairs(json.decode(line) or {}) do
                if item[2]=="snAcKc" and type(item[3])=="string" then
                    return assert(json.decode(item[3]), invalid)
                end
            end
        end
    end
    error(invalid)
end

function Photos.list(link, fetch)
    assert(Client.album(link), "Use a Google Photos shared album link.")
    local html, url = fetch(link)
    local data, total = Photos.first(html)
    assert(total >= 0 and total <= 20000 and total%1==0, invalid)
    local out, seen, cursors, count = {}, {}, {}, 0
    for page=1,100 do
        local rows = data[2]
        if rows == json.null and total==0 then rows={} end
        assert(type(rows)=="table", invalid)
        for _, row in ipairs(rows) do
            local id, info = row[1], row[2]
            assert(type(id)=="string" and id:match("^[%w_-]+$") and not seen[id], invalid)
            assert(type(info)=="table" and Client.image(info[1]), invalid)
            seen[id], count = true, count+1
            local tags = row[#row]
            if not (type(tags)=="table" and tags["76647426"]) then
                out[#out+1] = {id=id, url=info[1], taken=tonumber(row[3]) or 0,
                    revision=tostring(tonumber(row[6]) or 0).."/"..tostring(info[2]).."/"..tostring(info[3])}
            end
        end
        local cursor = data[3]
        if cursor == "" or cursor == json.null then
            assert(count==total and (#out>0 or total==0), invalid)
            return out
        end
        assert(count < total and type(cursor)=="string" and not cursors[cursor], invalid)
        cursors[cursor] = true
        data = more(fetch, url, html, cursor, page)
    end
    error(invalid)
end

function Photos.download(photo, w, h, fetch)
    -- Bounded, auto-oriented JPEG rendition. Center cropping happens locally.
    local size = math.min(2400, math.ceil(math.max(w,h)*1.55))
    local data = fetch(photo.url.."=w"..size.."-h"..size.."-rj")
    assert(data:sub(1,2)=="\255\216", "Google did not return a JPEG photo.")
    return data
end

return Photos
