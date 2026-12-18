-- Adaptador de datos de temas. El host decide cómo guardar y aplicar.
return function(host)
    assert(type(host) == "table", "Falta adaptador de Yin-UI")
    local keys = {"Background", "Secondary", "AccentOff", "Text", "TextDim", "Stroke", "Accent", "ToggleOn"}
    local function cleanName(value)
        if type(value) ~= "string" or #value > 48 or value:find("[%c]") then return nil end
        value = value:match("^%s*(.-)%s*$")
        if value == "" then return nil end
        return value
    end
    local function image(value)
        if value == nil or value == "" then return "" end
        if type(value) ~= "string" or #value > 500 then return nil end
        if value:match("^%d+$") or value:match("^rbxassetid://%d+$") then return value end
        if value:match("^https://raw%.githubusercontent%.com/[%w_.%-]+/[%w_.%-]+/[%w%._%-%/]+$") then return value end
        return nil
    end
    local function asset(value)
        if value == nil or value == "" then return "" end
        if type(value) ~= "string" or #value > 50 then return nil end
        if value:match("^%d+$") or value:match("^rbxassetid://%d+$") then return value end
        return nil
    end
    local function normalize(data)
        if type(data) ~= "table" or type(data.Palette) ~= "table" then return nil, "Paleta inválida" end
        local palette = {}
        for _, key in ipairs(keys) do
            local color = data.Palette[key]
            if type(color) ~= "table" then return nil, "Falta un color" end
            local copy = {}
            for i = 1, 3 do
                local value = color[i]
                if type(value) ~= "number" or value ~= value or value < 0 or value > 255 or value % 1 ~= 0 then
                    return nil, "Color inválido"
                end
                copy[i] = value
            end
            palette[key] = copy
        end
        local background = image(data.Background)
        local sound, video = asset(data.Sound), asset(data.Video)
        if background == nil or sound == nil or video == nil then return nil, "Recurso no compartible" end
        local volume = data.VideoVolume
        if volume ~= nil and (type(volume) ~= "number" or volume ~= volume or volume < 0 or volume > 1) then
            return nil, "Volumen inválido"
        end
        local icons, count = {}, 0
        if data.TabIcons ~= nil then
            if type(data.TabIcons) ~= "table" then return nil, "Íconos inválidos" end
            for key, value in pairs(data.TabIcons) do
                count = count + 1
                if count > 64 or type(key) ~= "string" or #key > 64 or key:find("[%c]") then return nil, "Íconos inválidos" end
                local id = asset(value)
                if id == nil then return nil, "Ícono no compartible" end
                icons[key] = id
            end
        end
        return {Palette=palette, Background=background, Sound=sound, Video=video,
            VideoLooped=data.VideoLooped ~= false, VideoVolume=volume or 0, TabIcons=icons}
    end
    local adapter = {}
    function adapter.capture(category)
        if category ~= "theme" then return nil, "Solo temas por ahora" end
        local name, data = host.getCurrentTheme()
        name = cleanName(name)
        if not name then return nil, "El tema no tiene nombre válido" end
        local safe, err = normalize(data)
        if not safe then return nil, err end
        return {version=1, name=name, theme=safe}
    end
    function adapter.apply(category, data)
        if category ~= "theme" or type(data) ~= "table" or data.version ~= 1 then return false, "Tema incompatible" end
        local name = cleanName(data.name)
        local safe, err = normalize(data.theme)
        if not name or not safe then return false, err or "Nombre inválido" end
        local base = "Comunidad - " .. name
        local candidate = base
        for i = 2, 1000 do
            if not host.themeExists(candidate) then break end
            candidate = base .. " (" .. i .. ")"
        end
        if host.themeExists(candidate) then return false, "No hay nombre disponible" end
        local ok, installed = pcall(host.installTheme, candidate, safe)
        if not ok or installed ~= true then return false, "No se pudo guardar" end
        local active, result = pcall(host.activateTheme, candidate)
        if not active or result == false then
            pcall(host.removeTheme, candidate)
            return false, "No se pudo aplicar"
        end
        return true, candidate
    end
    return adapter
end
