-- Ajustes visuales portables; no incluye favoritos, teclas ni datos personales.
return function(window)
    assert(type(window) == "table", "Falta ventana")
    local function valid(data)
        return type(data) == "table" and data.version == 1
            and (data.size == "Small" or data.size == "Large")
            and (data.iconLayout == "Original" or data.iconLayout == "Carousel")
    end
    return {
        capture = function()
            local data = {version=1, size=window.LibrarySizeMode or "Small", iconLayout=window.TabIconLayout or "Original"}
            if not valid(data) then return nil, "Ajustes incompatibles" end
            return data
        end,
        apply = function(data)
            if not valid(data) then return false, "Ajustes incompatibles" end
            if type(window.SetLibraryVersion) ~= "function" or type(window.SetTabIconLayout) ~= "function" then
                return false, "Ajustes no disponibles"
            end
            local oldSize, oldLayout = window.LibrarySizeMode, window.TabIconLayout
            local ok = pcall(function()
                window:SetLibraryVersion(data.size == "Large")
                window:SetTabIconLayout(data.iconLayout)
            end)
            if not ok then
                pcall(window.SetLibraryVersion, window, oldSize == "Large")
                pcall(window.SetTabIconLayout, window, oldLayout or "Original")
                return false, "No se pudieron aplicar los ajustes"
            end
            return true
        end,
    }
end
