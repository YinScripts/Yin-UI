-- Une los componentes de Comunidad con el registro de temas de una ventana Yin-UI.
-- El código que vive dentro de CreateWindow entrega las funciones privadas necesarias.
return function(deps)
    assert(type(deps) == "table" and type(deps.window) == "table", "Falta ventana")
    assert(type(deps.makeThemeAdapter) == "function", "Falta adaptador de temas")
    assert(type(deps.makeImageResolver) == "function", "Falta resolutor de imágenes")
    assert(type(deps.createTab) == "function", "Falta interfaz de Comunidad")
    assert(type(deps.request) == "function", "El ejecutor no admite HTTP")
    assert(type(deps.apiUrl) == "string" and deps.apiUrl ~= "", "Falta URL de Comunidad")
    for _, name in ipairs({"getCurrentTheme", "themeExists", "installTheme", "activateTheme", "removeTheme"}) do
        assert(type(deps[name]) == "function", "Falta función de temas: " .. name)
    end
    local adapter = deps.makeThemeAdapter({
        getCurrentTheme = deps.getCurrentTheme,
        themeExists = deps.themeExists,
        installTheme = deps.installTheme,
        activateTheme = deps.activateTheme,
        removeTheme = deps.removeTheme,
    })
    local resolve = deps.makeImageResolver(deps.request)
    local config = type(deps.makeConfigAdapter) == "function" and deps.makeConfigAdapter(deps.window) or nil
    local toggle = type(deps.makeToggleAdapter)=="function" and type(deps.toggleHost)=="table" and deps.makeToggleAdapter(deps.toggleHost) or nil
    local options = {
        apiUrl = deps.apiUrl,
        request = deps.request,
        getTheme = deps.getTheme,
        bindThemeRefresh = deps.bindThemeRefresh,
        bindNavIcon = deps.bindNavIcon,
        resolveImage = resolve,
        listBuiltins = deps.listBuiltins,
        configGroups = config and config.groups or nil,
        inspectToggle = function(data)
            if not toggle then return nil end
            return toggle.inspect(data)
        end,
        capture = function(category, action)
            if category == "other" then return {kind="other",version=1} end
            if category == "toggle" and toggle then return toggle.capture(action) end
            if category == "config" and config then return config.capture(action) end
            if category ~= "theme" then return nil, "Compartir configuraciones todavía no está disponible" end
            return adapter.capture(category)
        end,
        apply = function(category, data, title)
            if category == "toggle" and toggle then return toggle.apply(data,title) end
            if category == "config" and config then return config.apply(data) end
            if category ~= "theme" then return false, "Aplicar configuraciones todavía no está disponible" end
            return adapter.apply(category, data)
        end,
    }
    return deps.createTab(deps.window, options)
end
