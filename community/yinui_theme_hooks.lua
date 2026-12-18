-- Conecta el registro privado de Yin-UI al adaptador de temas.
-- La integración debe aportar persistencia con confirmación de escritura.
return function(runtime)
    assert(type(runtime) == "table", "Falta registro de Yin-UI")
    for _, name in ipairs({"currentName", "paletteToArray", "applyRuntime", "clearRuntime", "persist", "setTheme"}) do
        assert(type(runtime[name]) == "function", "Falta función: " .. name)
    end
    assert(type(runtime.customThemes) == "table" and type(runtime.customOrder) == "table", "Falta registro de temas personalizados")
    assert(type(runtime.palettes) == "table", "Faltan paletas")
    local keys = {"Background", "Secondary", "AccentOff", "Text", "TextDim", "Stroke", "Accent", "ToggleOn"}
    local function removeOrder(name)
        for i = #runtime.customOrder, 1, -1 do
            if runtime.customOrder[i] == name then table.remove(runtime.customOrder, i) end
        end
    end
    local function refresh()
        if type(runtime.refresh) == "function" then pcall(runtime.refresh) end
    end
    local host = {}
    function host.getCurrentTheme()
        local name = runtime.currentName()
        if type(name) ~= "string" then return nil, nil end
        local custom = runtime.customThemes[name]
        if custom then return name, custom end
        local source = runtime.palettes[name]
        if type(source) ~= "table" then return nil, nil end
        local out = {}
        for _, key in ipairs(keys) do
            local ok, value = pcall(runtime.paletteToArray, source[key])
            if not ok or type(value) ~= "table" then return nil, nil end
            out[key] = value
        end
        local background = type(runtime.backgrounds) == "table" and runtime.backgrounds[name] or ""
        local video = type(runtime.videos) == "table" and runtime.videos[name] or nil
        local sound = type(runtime.sounds) == "table" and runtime.sounds[name] or ""
        local icons = type(runtime.icons) == "table" and runtime.icons[name] or nil
        return name, {Palette=out, Background=background or "", Sound=sound or "",
            Video=type(video) == "table" and video.Id or "",
            VideoLooped=type(video) ~= "table" or video.Looped ~= false,
            VideoVolume=type(video) == "table" and video.Volume or 0,
            TabIcons=icons}
    end
    function host.themeExists(name)
        return runtime.customThemes[name] ~= nil or runtime.palettes[name] ~= nil
    end
    function host.installTheme(name, data)
        if host.themeExists(name) then return false end
        local applied, result = pcall(runtime.applyRuntime, name, data)
        if not applied or result ~= true then pcall(runtime.clearRuntime, name); return false end
        runtime.customThemes[name] = data
        table.insert(runtime.customOrder, name)
        local saved, persisted = pcall(runtime.persist)
        if not saved or persisted ~= true then
            runtime.customThemes[name] = nil
            removeOrder(name)
            pcall(runtime.clearRuntime, name)
            return false
        end
        refresh()
        return true
    end
    function host.activateTheme(name)
        local ok, result = pcall(runtime.setTheme, name)
        return ok and result ~= false
    end
    function host.removeTheme(name)
        local previous = runtime.customThemes[name]
        if previous == nil then return false end
        local position
        for i, value in ipairs(runtime.customOrder) do if value == name then position = i; break end end
        runtime.customThemes[name] = nil
        removeOrder(name)
        pcall(runtime.clearRuntime, name)
        local ok, saved = pcall(runtime.persist)
        if not ok or saved ~= true then
            runtime.customThemes[name] = previous
            table.insert(runtime.customOrder, position or (#runtime.customOrder + 1), name)
            pcall(runtime.applyRuntime, name, previous)
            refresh()
            return false
        end
        refresh()
        return true
    end
    return host
end
