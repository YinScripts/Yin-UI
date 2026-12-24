-- Yin UI: descarga concurrente con límite de trabajadores
-- Versión fija: evita mezclar fragmentos de distintas actualizaciones en caché.
local base = "https://raw.githubusercontent.com/YinScripts/Yin-UI/a13c160f22a26aebc234904605b9d4a38528f225/dist/partes/"
local total, workers = 49, 6
local function yyXor(s)
    local KEY = { 121, 55, 81, 33, 107, 90, 50, 35, 112, 76, 57, 118, 72, 52 }
    local kl, n = #KEY, #s
    local bxor = bit32 and bit32.bxor
    if not bxor then return nil end
    if type(buffer) == "table" and buffer.fromstring then
        local b = buffer.fromstring(s)
        local readu8, writeu8 = buffer.readu8, buffer.writeu8
        -- 21/12 (lag al ejecutar): de a 4 bytes (clave repetida a 28 bytes); mismo resultado, ~7 veces mas rapido
        if buffer.readu32 and buffer.writeu32 and buffer.create then
            local kb = buffer.create(28)
            for k = 0, 27 do buffer.writeu8(kb, k, KEY[k % 14 + 1]) end
            local kw = {}
            for k = 0, 6 do kw[k] = buffer.readu32(kb, k * 4) end
            local readu32, writeu32 = buffer.readu32, buffer.writeu32
            local i, j = 0, 0
            while i + 4 <= n do
                writeu32(b, i, bxor(readu32(b, i), kw[j]))
                i = i + 4
                j = j + 1
                if j == 7 then j = 0 end
            end
            while i < n do
                writeu8(b, i, bxor(readu8(b, i), KEY[i % 14 + 1]))
                i = i + 1
            end
            return buffer.tostring(b)
        end
        for i = 0, n - 1 do
            writeu8(b, i, bxor(readu8(b, i), KEY[i % kl + 1]))
        end
        return buffer.tostring(b)
    end
    local out, byte, char = {}, string.byte, string.char
    for i = 1, n do out[i] = char(bxor(byte(s, i), KEY[(i - 1) % kl + 1])) end
    return table.concat(out)
end
local fs = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local dirOk = fs and type(makefolder) == "function" and type(isfolder) == "function"
local tag = (base:match("Yin%-UI/(%x+)/") or "x"):sub(1, 12)
local cachePath = (dirOk and "yyc/l_" or "yyc_l_") .. tag .. ".bin"
local END = "\n--yyend"
local t0 = os.clock()
if fs then
    local ok, src = pcall(function()
        if isfile(cachePath) then return yyXor(readfile(cachePath)) end
    end)
    if ok and type(src) == "string" and src:sub(-#END) == END then
        local fn = loadstring(src, "Yin UI")
        if fn then
            print(("[Yin UI] desde el celular: %d ms"):format(math.floor((os.clock() - t0) * 1000)))
            return fn()
        end
    end
    if ok and src ~= nil and type(delfile) == "function" then pcall(delfile, cachePath) end
end
local partes, nextIndex, completed, firstError = {}, 1, 0, nil
for _ = 1, workers do
    task.spawn(function()
        while true do
            local i = nextIndex
            nextIndex = nextIndex + 1
            if i > total then break end
            local url = base .. string.format("%03d.txt", i)
            local ok, data = pcall(function() return game:HttpGet(url, true) end)
            if not ok or type(data) ~= "string" or #data == 0 then
                firstError = firstError or ("Yin UI: no se pudo descargar " .. url .. ": " .. tostring(data))
            else
                partes[i] = data
            end
            completed = completed + 1
        end
    end)
end
while completed < total do task.wait() end
if firstError then error(firstError) end
local source = table.concat(partes)
local fn, err = loadstring(source, "Yin UI")
if not fn then error("Yin UI: no se pudo compilar: " .. tostring(err)) end
print(("[Yin UI] descargada (versión nueva o primera vez): %d ms"):format(math.floor((os.clock() - t0) * 1000)))
if fs then
    task.spawn(function()
        pcall(function()
            if dirOk and not isfolder("yyc") then makefolder("yyc") end
            local enc = yyXor(source .. END)
            if enc then writefile(cachePath, enc) end
            if dirOk and type(listfiles) == "function" and type(delfile) == "function" then
                for _, f in ipairs(listfiles("yyc")) do
                    local name = tostring(f):match("[^/\\]+$") or ""
                    if name:sub(1, 2) == "l_" and ("yyc/" .. name) ~= cachePath then pcall(delfile, f) end
                end
            end
        end)
    end)
end
return fn()
