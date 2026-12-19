from pathlib import Path

root = Path(__file__).resolve().parent
repo = root.parent if (root.parent / "src/template").is_dir() else root / "repo"
modules = [
    ("makeCommunityTab", "client.lua"),
    ("makeThemeAdapter", "theme_adapter.lua"),
    ("makeImageResolver", "github_images.lua"),
    ("makeConfigAdapter", "config_adapter.lua"),
    ("makeToggleAdapter", "toggle_adapter.lua"),
    ("makeHooks", "yinui_theme_hooks.lua"),
    ("makePersist", "verified_theme_persist.lua"),
    ("attachBridge", "yinui_bridge.lua"),
]
parts = ["-- Comunidad puede desactivarse pasando Comunidad=false a CreateWindow.\n",
         "if options.Comunidad ~= false then\n", "    local okCommunity, communityError = pcall(function()\n"]
for name, file in modules:
    parts += [f"        local {name} = (function()\n", (root / file).read_text(), "\n        end)()\n"]
parts.append(r'''
        local settings = type(options.Comunidad) == "table" and options.Comunidad or {}
        local communityUrl = settings.apiUrl or "https://yin-comunidad-api.pixel-aventura.workers.dev"
        local httpRequest = settings.request or (syn and syn.request) or (http and http.request) or fluxus_request or http_request or request
        assert(type(httpRequest) == "function", "El ejecutor no admite HTTP")
        assert(type(communityUrl) == "string" and communityUrl ~= "", "Falta URL de Comunidad")
        local persist = function() return false end
        if type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function" then
            persist = makePersist({path=CUSTOM_THEMES_FILE, read=readfile, write=writefile, exists=isfile,
                encode=function(value) return HttpService:JSONEncode(value) end,
                snapshot=function() return {Themes=CustomThemes, Order=CustomThemeOrder} end})
        end
        local host = makeHooks({
            customThemes=CustomThemes, customOrder=CustomThemeOrder, palettes=ThemePalettes,
            backgrounds=ThemeBackgroundImages, videos=ThemeBackgroundVideos,
            sounds=ThemeClickSounds, icons=ThemeTabIcons,
            currentName=function() return Window.CurrentTheme end,
            paletteToArray=colorToArray, applyRuntime=applyCustomThemeToRuntime,
            clearRuntime=function(name)
                ThemePalettes[name]=nil; ThemeBackgroundImages[name]=nil; ThemeBackgroundVideos[name]=nil
                ThemeClickSounds[name]=nil; ThemeTabIcons[name]=nil
            end,
            persist=persist,
            setTheme=function(name) Window:SetTheme(name); return Window.CurrentTheme == name end,
            refresh=function() if Window._RefreshCommunityThemes then Window._RefreshCommunityThemes() end end,
        })
        host.window=Window; host.apiUrl=communityUrl; host.request=httpRequest
        host.makeThemeAdapter=makeThemeAdapter; host.makeImageResolver=makeImageResolver
        host.makeConfigAdapter=makeConfigAdapter; host.createTab=makeCommunityTab
        host.makeToggleAdapter=makeToggleAdapter
        local studio=FloatingPillV5.Studio
        local function findBuiltin(id)
            for _,entry in ipairs(Window._GlobalOptionRegistry or {}) do
                if entry.Id==id and entry.Kind=="Toggle" and type(entry.GetValue)=="function" and type(entry.SetValue)=="function" then return entry end
            end
        end
        host.listBuiltins=function()
            local result={}
            for _,entry in ipairs(Window._GlobalOptionRegistry or {}) do
                if entry.Kind=="Toggle" and type(entry.Id)=="string" and type(entry.GetValue)=="function" and type(entry.SetValue)=="function" then
                    table.insert(result,{id=entry.Id,name=entry.NameSpanish or entry.Id})
                end
            end
            return result
        end
        host.toggleHost={
            sanitizeDesign=function(data)
                if type(data)~="table" then return nil end
                return studio.Sanitize(data,false)
            end,
            captureDesign=function() return studio.Copy(studio.Data.Global) end,
            hasBuiltin=function(id) return findBuiltin(id)~=nil end,
            applyDesign=function(design,action,title)
                if type(readfile)~="function" or type(writefile)~="function" or type(isfile)~="function" then return false end
                local target=action.type=="builtin" and findBuiltin(action.id) or nil
                if action.type=="builtin" and not target then return false end
                local save=makePersist({path=studio.File,read=readfile,write=writefile,exists=isfile,
                    encode=function(value) return HttpService:JSONEncode(value) end,
                    snapshot=function() return {Version=1,Global=studio.Data.Global,Overrides=studio.Data.Overrides} end})
                local previous=studio.Copy(studio.Data.Global)
                studio.Data.Global=studio.Sanitize(design,false)
                if not save() then studio.Data.Global=previous;return false end
                studio.ApplyAll()
                if target then
                    local ok=pcall(function()
                        local tab=assert(Window.CommunityTab)
                        local label=type(title)=="string" and title:sub(1,60) or "Toggle compartido"
                        tab:CreateFloatingToggle(label,label,target.GetValue(),function(value) target.SetValue(value) end)
                    end)
                    if not ok then studio.Data.Global=previous;save();studio.ApplyAll();return false end
                end
                return true
            end,
        }
        Window.CommunityTab=attachBridge(host)
    end)
    if not okCommunity then warn("[Yin Comunidad] " .. tostring(communityError)) end
end
''')
out = repo / "src/modules/43_Community.lua"
out.write_text("".join(parts))

themes = repo / "src/template/025.txt"
source = themes.read_text()
old = "    ThemeSearchBox:GetPropertyChangedSignal(\"Text\"):Connect(applyThemeSearch)\n    rebuildThemeCards()"
new = "    Window._RefreshCommunityThemes = rebuildThemeCards\n" + old
if "    Window._RefreshCommunityThemes = rebuildThemeCards\n" not in source:
    assert source.count(old) == 1
    themes.write_text(source.replace(old, new))

tail = repo / "src/template/039.txt"
source = tail.read_text()
old = '    if options.FanArt == true then Window:CreateFanArtTab() end\n\n    return Window'
new = '    if options.FanArt == true then Window:CreateFanArtTab() end\n\n    --[[YINMODULE:43_Community.lua]]\n\n    return Window'
if "--[[YINMODULE:43_Community.lua]]" not in source:
    assert source.count(old) == 1
    tail.write_text(source.replace(old, new))
print("Preparada integración optativa de Comunidad")
