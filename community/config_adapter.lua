-- Ajustes visuales portables; no incluye favoritos, teclas ni datos personales.
return function(window)
    assert(type(window) == "table", "Falta ventana")
    local effects={Off=true,WhiteCyan=true,WhitePink=true,Rainbow=true,CatRainbow=true,RainbowDarkWhite=true,
        ErisRainbow=true,ShylfieRainbow=true,SukunaRainbow=true,NeonPulse=true,GoldenShine=true,
        FireEffect=true,IceBlue=true,PurpleGlow=true,MatrixGreen=true,RainbowFast=true,Sunset=true,
        Aurora=true,Ocean=true,CottonCandy=true,Lava=true,Galaxy=true,Mint=true,Vaporwave=true,
        Sakura=true,Toxic=true,Christmas=true,Chrome=true,Electric=true,Heartbeat=true}
    local function valid(data)
        return type(data) == "table" and data.version == 1
            and (data.size == "Small" or data.size == "Large")
            and (data.iconLayout == "Original" or data.iconLayout == "Carousel")
            and (data.effect == nil or (type(data.effect)=="string" and effects[data.effect]==true))
    end
    return {
        capture = function()
            local data = {version=1, size=window.LibrarySizeMode or "Small", iconLayout=window.TabIconLayout or "Original"}
            if effects[window.CurrentTextEffect] then data.effect=window.CurrentTextEffect end
            if not valid(data) then return nil, "Ajustes incompatibles" end
            return data
        end,
        apply = function(data)
            if not valid(data) then return false, "Ajustes incompatibles" end
            if type(window.SetLibraryVersion) ~= "function" or type(window.SetTabIconLayout) ~= "function" then
                return false, "Ajustes no disponibles"
            end
            if data.effect ~= nil and type(window.SetTextEffect) ~= "function" then return false,"Efecto no disponible" end
            local oldSize, oldLayout, oldEffect = window.LibrarySizeMode, window.TabIconLayout, window.CurrentTextEffect
            local ok = pcall(function()
                window:SetLibraryVersion(data.size == "Large")
                window:SetTabIconLayout(data.iconLayout)
                if data.effect then window:SetTextEffect(data.effect) end
            end)
            if not ok then
                pcall(window.SetLibraryVersion, window, oldSize == "Large")
                pcall(window.SetTabIconLayout, window, oldLayout or "Original")
                if data.effect and effects[oldEffect] then pcall(window.SetTextEffect,window,oldEffect) end
                return false, "No se pudieron aplicar los ajustes"
            end
            return true
        end,
    }
end
