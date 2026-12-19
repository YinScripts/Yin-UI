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
    -- Usa los mismos identificadores y sufijos que Place Stats / Export Stats.
    local function statsMap()
        local seen, list = {}, {}
        for _,entry in ipairs(window._GlobalOptionRegistry or {}) do
            if entry.Kind=="Slider" and type(entry.GetValue)=="function" and type(entry.SetValue)=="function" then
                local base=tostring(entry.Id)
                seen[base]=(seen[base] or 0)+1
                local id=seen[base]>1 and (base.."#"..seen[base]) or base
                list[#list+1]={id=id,tab=base:match("^(.-)::") or base,entry=entry}
            end
        end
        return list
    end
    local function finite(v) return type(v)=="number" and v==v and v~=math.huge and v~=-math.huge end
    return {
        groups = function()
            local seen,groups={},{}
            for _,item in ipairs(statsMap()) do
                if not seen[item.tab] then seen[item.tab]=true;groups[#groups+1]=item.tab end
            end
            return groups
        end,
        capture = function(action)
            if type(action)=="table" and action.stats==true then
                local sliders,count={},0
                for _,item in ipairs(statsMap()) do
                    if action.group==nil or item.tab==action.group then
                        local ok,value=pcall(item.entry.GetValue)
                        if ok and finite(value) then sliders[item.id]=value;count=count+1 end
                    end
                end
                if count==0 then return nil,"No hay ajustes disponibles en la selección." end
                return {kind="stats",version=1,sliders=sliders}
            end
            local data = {version=1, size=window.LibrarySizeMode or "Small", iconLayout=window.TabIconLayout or "Original"}
            if effects[window.CurrentTextEffect] then data.effect=window.CurrentTextEffect end
            if not valid(data) then return nil, "Ajustes incompatibles" end
            return data
        end,
        apply = function(data)
            if type(data)=="table" and data.kind=="stats" and data.version==1 and type(data.sliders)=="table" then
                local byId={}
                for _,item in ipairs(statsMap()) do byId[item.id]=item.entry end
                local applied,skipped=0,0
                for id,raw in pairs(data.sliders) do
                    local entry=byId[id]
                    local value=type(raw)=="number" and raw or nil
                    if entry and finite(value) then
                        local lo,hi=tonumber(entry.Min),tonumber(entry.Max)
                        if lo and hi then value=math.max(lo,math.min(hi,value)) end
                        if pcall(entry.SetValue,value) then applied=applied+1 else skipped=skipped+1 end
                    else skipped=skipped+1 end
                end
                if applied==0 then return false,"No hay ajustes compatibles para aplicar." end
                return true,tostring(applied).." ajuste(s) aplicado(s)"..(skipped>0 and (" · "..skipped.." omitido(s)") or "")
            end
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
