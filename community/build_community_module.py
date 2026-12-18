from pathlib import Path

root = Path(__file__).resolve().parent
repo = root.parent if (root.parent / "src/template").is_dir() else root / "repo"
modules = [
    ("makeCommunityTab", "client.lua"),
    ("makeThemeAdapter", "theme_adapter.lua"),
    ("makeImageResolver", "github_images.lua"),
    ("makeConfigAdapter", "config_adapter.lua"),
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
