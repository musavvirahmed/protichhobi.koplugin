-- The only outbound requests are to the public album service and its image CDN.
local Client = {}

local function hostOf(url)
    if type(url) ~= "string" or #url > 8192 or url:find("[%c%s\\]") then return end
    return url:match("^https://([%w%.%-]+)/")
end

function Client.album(url)
    local host = hostOf(url)
    if host == "photos.app.goo.gl" then
        return url:match("^https://photos%.app%.goo%.gl/[%w_-]+") ~= nil
    end
    return host == "photos.google.com" and url:match("^https://photos%.google%.com/share/[%w_-]+") ~= nil
end

function Client.image(url)
    return (hostOf(url) or ""):match("^lh%d+%.googleusercontent%.com$") ~= nil
end

-- LuaSec verifies the chain, but does not check the DNS identity by default.
function Client.matches(host, names)
    for _, name in ipairs(names or {}) do
        name = name:lower()
        if name == host or name == host:gsub("^[^.]+%.", "*.") then return true end
    end
    return false
end

local function request(root, url, host, body, limit)
    local http = require("socket.http")
    local https = require("ssl.https")
    local ltn12 = require("ltn12")
    assert(not http.PROXY, "Disable KOReader’s HTTP proxy to sync.")
    local connect = https.tcp{
        cafile = root.."/protichhobi/network/gts.pem",
        verify = "peer", protocol = "any",
        options = {"all", "no_sslv2", "no_sslv3", "no_tlsv1", "no_tlsv1_1"},
    }
    local function create()
        local conn = connect()
        local start = conn.connect
        function conn:connect(domain, port)
            assert(domain == host and tonumber(port) == 443)
            assert(start(self, domain, port))
            local san = self.sock:getpeercertificate():extensions()["2.5.29.17"]
            if not (san and Client.matches(host, san.dNSName)) then
                self:close()
                return nil, "Invalid certificate hostname"
            end
            return 1
        end
        return conn
    end
    local headers = {["user-agent"]="Mozilla/5.0", ["accept-encoding"]="identity"}
    if body then
        headers["content-type"] = "application/x-www-form-urlencoded;charset=UTF-8"
        headers["content-length"] = tostring(#body)
        headers["x-same-domain"] = "1"
        headers.origin = "https://photos.google.com"
        headers.referer = headers.origin.."/"
    end
    local chunks, total, deadline = {}, 0, os.time()+45
    local function sink(data)
        if data then
            total = total + #data
            if total > limit or os.time() > deadline then return nil, "Download limit" end
            chunks[#chunks+1] = data
        end
        return 1
    end
    local timeout = https.TIMEOUT
    https.TIMEOUT = 15
    local ok, res, code, response = pcall(http.request, {
        url=url, create=create, redirect=false, headers=headers, sink=sink,
        method=body and "POST" or "GET", source=body and ltn12.source.string(body),
    })
    https.TIMEOUT = timeout
    assert(ok and res, "Secure download failed. Check Wi-Fi, device clock and certificates.")
    return table.concat(chunks), code, response
end

function Client.fetch(root, url, body)
    local image = Client.image(url)
    for _=1,5 do
        local host = hostOf(url)
        assert(host and (image and Client.image(url) or not image and
            (Client.album(url) or body and host=="photos.google.com")), "Unsupported link or Google sign-in required.")
        local data, code, headers = request(root, url, host, body, image and 8388608 or 6291456)
        if code == 200 then return data, url end
        assert(not body and code >= 301 and code <= 308 and headers.location,
            "Google returned HTTP "..tostring(code)..". Check the shared link and try later.")
        url = require("socket.url").absolute(url, headers.location)
    end
    error("Too many redirects. Try the full shared album URL.")
end

return Client
