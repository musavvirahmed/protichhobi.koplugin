local Client = require("protichhobi/network/client")
local Config = {
    options = {
        image_style = {{"newsprint","Newsprint"},{"photographic","Photographic"},{"ordered","Ordered"},{"natural","Natural"}},
        selection = {{"album_order","Album order"},{"random","Random"},{"taken","Newest photographed"},{"discovered","Newly discovered"}},
        photo_count = {{10,"10"},{5,"5"}},
        sync_mode = {{"manual","Manual"},{"launch","On launch"},{"daily","Daily on launch"}},
    }
}

function Config.parse(raw)
    assert(type(raw)=="table","Invalid protichhobi.json. Check your settings file.")
    local cfg = {album_url=raw.album_url or ""}
    assert(cfg.album_url=="" or Client.album(cfg.album_url),"Enter a valid Google Photos share link.")
    for key,choices in pairs(Config.options) do
        local value = raw[key]
        if value==nil then value=choices[1][1] end
        for _,option in ipairs(choices) do
            if value==option[1] then cfg[key]=value end
        end
        assert(cfg[key]~=nil,"Invalid setting in protichhobi.json: "..key)
    end
    return cfg
end

return Config
