local json = require("rapidjson")
local fixture = {link="https://photos.google.com/share/album?key=test"}

function fixture.rows(ids)
    local rows = {}
    for _,id in ipairs(ids) do
        rows[#rows+1] = {id, {"https://lh3.googleusercontent.com/pw/"..id,640,480},
            string.byte(id),json.null,0,100}
    end
    return rows
end

function fixture.html(ids,total,token)
    local meta = {}
    for i=1,21 do meta[i]=json.null end
    meta[22] = total or #ids
    local data = {json.null,fixture.rows(ids),token or "",meta}
    return [[<script>{"FdrFJe":"1","bl":"boq_photosuiserver_1"}</script>]]
        .."AF_initDataCallback({key:'ds:1', data:"..json.encode(data)..", sideChannel: {}});"
end

return fixture
