-- Resuelve portadas de GitHub a assets locales; el host aporta el transporte.
return function(httpRequest)
    assert(type(httpRequest) == "function", "Falta transporte HTTP")
    local maxBytes = 2 * 1024 * 1024
    local function looksLikeImage(data, extension)
        if type(data) ~= "string" or #data < 12 or #data > maxBytes then return false end
        if extension == "png" then return data:sub(1, 8) == "\137PNG\r\n\26\n" end
        if extension == "jpg" or extension == "jpeg" then return data:sub(1, 3) == "\255\216\255" end
        if extension == "webp" then return data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" end
        return false
    end
    local function extensionOf(url)
        if type(url) ~= "string" or #url > 500 then return nil end
        if not url:match("^https://raw%.githubusercontent%.com/[%w_.%-]+/[%w_.%-]+/[%w%._%-%/]+$") then return nil end
        local ext = url:match("%.([%a]+)$")
        ext = ext and string.lower(ext)
        if ext == "png" or ext == "jpg" or ext == "jpeg" or ext == "webp" then return ext end
        return nil
    end
    return function(url)
        local ext = extensionOf(url)
        if not ext then return nil, "Enlace de imagen inválido" end
        if type(readfile) ~= "function" or type(writefile) ~= "function"
            or type(isfile) ~= "function" or type(getcustomasset) ~= "function" then
            return nil, "El ejecutor no admite caché de imágenes"
        end
        local hash = 5381
        for i = 1, #url do hash = (hash * 33 + string.byte(url, i)) % 4294967296 end
        local directory = type(isfolder) == "function" and type(makefolder) == "function"
        local prefix = directory and "yycommunity/img_" or "yycommunity_img_"
        local file = prefix .. string.format("%08x", hash) .. "." .. ext
        local meta = file .. ".txt"
        local cached = false
        pcall(function()
            if isfile(file) and isfile(meta) and readfile(meta) == url then
                cached = looksLikeImage(readfile(file), ext)
            end
        end)
        if not cached then
            local ok, response = pcall(httpRequest, {Url=url, Method="GET"})
            if not ok or type(response) ~= "table" then return nil, "No se pudo descargar" end
            local status = tonumber(response.StatusCode or response.Status or 0) or 0
            local data = response.Body
            if status < 200 or status >= 300 or not looksLikeImage(data, ext) then return nil, "Imagen inválida o demasiado grande" end
            local saved = pcall(function()
                if directory and not isfolder("yycommunity") then makefolder("yycommunity") end
                writefile(file, data)
                writefile(meta, url)
            end)
            if not saved then return nil, "No se pudo guardar la imagen" end
        end
        local ok, result = pcall(getcustomasset, file)
        if not ok or type(result) ~= "string" or result == "" then return nil, "No se pudo abrir la imagen" end
        return result
    end
end
