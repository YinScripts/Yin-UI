local function BuildAjustesExtras(Window, AutoTabAjustes, getSlidersHidden, setSlidersHidden, getChatCornerMessagesEnabled, setChatCornerMessagesEnabled)
    local page = AutoTabAjustes._ContentParent or AutoTabAjustes.Page
    -- Secciones de Ajustes (como Move / Map / Extra): cada grupo marca lo que creó con su sección.
    local function seccion(id)
        for _, ch in ipairs(page:GetChildren()) do
            if ch:IsA("GuiObject") and ch:GetAttribute("YYAjSec") == nil then ch:SetAttribute("YYAjSec", id) end
        end
    end

    RowKit.SettingsHeader(page, 74530897423840, "Idioma", "Language", "Idioma de toda la interfaz", "Language of the whole interface")
    RowKit.Segmented(page, {
        { key = "auto", es = "Auto", en = "Auto" },
        { key = "es", es = "Español", en = "Español" },
        { key = "en", es = "English", en = "English" },
    }, YLang.Mode or "auto", function(mode)
        YLang.SetMode(mode)
    end)
    seccion("general")

    RowKit.SettingsHeader(page, 138141460046805, "Ícono flotante", "Floating icon", "Bloqueá el ícono para que no se mueva", "Lock the icon so it can't be moved")
    AutoTabAjustes:CreateToggle("Freeze Icono", "Freeze Icon", false, function(state)
        IconoCongelado = state
        if Window.Dragon and Window.Dragon.Draggable then
            Window.Dragon.Draggable = not state
        end
        if state then
            AutoTabAjustes:CreateLabel("Icono congelado (No se puede mover)", "Icon frozen (Cannot be moved)", 11)
        end
    end)
    seccion("interfaz")

    RowKit.SettingsHeader(page, 110031536363644, "Chat", "Chat", "Avisos del chat en la esquina de la pantalla", "Chat notices in the screen corner")
    AutoTabAjustes:CreateToggle(
        "Mensajes del Chat en esquina",
        "Chat Corner Messages",
        getChatCornerMessagesEnabled(),
        function(state)
            setChatCornerMessagesEnabled(state)
            SavedConfig.ChatCornerMessages = state
            SaveConfig()
        end
    )

    RowKit.SettingsHeader(page, 72126043741813, "Sonidos", "Sounds", "Sonidos de clic según el tema activo", "Click sounds based on the active theme")
    AutoTabAjustes:CreateToggle("Sonidos Dinámicos", "Dynamic Sounds", DynamicClickSoundsEnabled, function(state)
        DynamicClickSoundsEnabled = state
        AutoTabAjustes:CreateLabel(
            state and " Sonidos por tema activados" or " Sonidos desactivados",
            state and " Theme sounds enabled"      or " Sounds disabled",
            11
        )
    end)
    seccion("general")

    RowKit.SettingsHeader(page, 76854672555792, "Sliders", "Sliders", "Mostrá u ocultá todos los sliders", "Show or hide every slider")
    AutoTabAjustes:CreateToggle("Ocultar Sliders", "Hide Sliders", getSlidersHidden(), function(state)
        setSlidersHidden(state)
        for _, obj in ipairs(Window.ScreenGui:GetDescendants()) do
            if obj:GetAttribute("IsSliderHolder") then
                obj.Visible = not state
            end
        end
        SavedConfig.HideSliders = state
        SaveConfig()
    end)

    AutoTabAjustes:CreateToggle("Nieve (tema Navidad)", "Snow (Christmas theme)",
        not Window.GetSnowEnabled or Window.GetSnowEnabled(), function(state)
        if Window.SetSnowEnabled then Window.SetSnowEnabled(state) end
    end)
    AutoTabAjustes:CreateToggle("Interfaz 3D (beta)", "3D interface (beta)",
        Window.Get3DEnabled and Window.Get3DEnabled() or false, function(state)
        if Window.Set3DEnabled then Window.Set3DEnabled(state) end
    end)
    AutoTabAjustes:CreateToggle("Animación de pestañas", "Tab animation",
        not Window.GetTabAnimEnabled or Window.GetTabAnimEnabled(), function(state)
        if Window.SetTabAnimEnabled then Window.SetTabAnimEnabled(state) end
    end)
    seccion("interfaz")

    RowKit.SettingsHeader(page, 92038302677245, "Plataforma", "Platform", "Ajusta el tamaño de la ventana al dispositivo", "Fits the window size to your device")
    RowKit.Segmented(page, {
        { key = "Auto",   es = "Auto",  en = "Auto"   },
        { key = "PC",     es = "PC",    en = "PC"     },
        { key = "Mobile", es = "Móvil", en = "Mobile" },
    }, SavedConfig.PlatformMode or "Auto", function(mode)
        SavedConfig.PlatformMode = mode
        SaveConfig()
        Window.UpdateWindowSize()
    end)
    seccion("general")

    RowKit.SettingsHeader(page, 91328661401828, "Estilo de Toggle Flotante", "Floating Toggle Style",
        "Se aplica al instante, incluso a los toggles que ya tenés flotando",
        "Applies instantly, even to toggles you already have floating")
    RowKit.Segmented(page, {
        { key = "Pill",   es = "Píldora", en = "Pill"   },
        { key = "Circle", es = "Círculo", en = "Circle" },
    }, SavedConfig.FloatingToggleStyle or "Pill", function(styleValue)
        SavedConfig.FloatingToggleStyle = styleValue
        SaveConfig()
        Window.ApplyFloatingStyle()
    end)
    FloatingPillV5.Studio.BuildEntry(page, Window)

    RowKit.SettingsHeader(page, 91328661401828, "Tamaño de los toggles flotantes", "Floating toggle size",
        "Deslizá para achicarlos o agrandarlos; se ve al instante en los que ya tenés afuera. Tocá el porcentaje para volver a 100%",
        "Slide to make them smaller or bigger; the ones already out change instantly. Tap the percentage to go back to 100%")
    -- Barra de tamaño: 50% a 200% de a 5. Se ve en vivo al arrastrar y se guarda al soltar.
    do
        local MIN, MAX, STEP = 0.5, 2, 0.05
        local actual = FloatingPillV5.ScaleBase()
        local card = mk("Frame", {
            Parent = page, Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Theme.Secondary,
            BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 9,
        })
        card.Name = "YYFloatSize"
        card:SetAttribute("ThemeRole", "Secondary")
        corner(card, 14)
        stroke(card, Theme.Stroke, 1, 0.6)

        local function botonTam(texto, pos, ancho)
            local b = mk("TextButton", {
                Parent = card, Size = UDim2.fromOffset(ancho, 34), Position = pos, AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.8, BorderSizePixel = 0, Text = texto,
                TextColor3 = Theme.Text, Font = Enum.Font.GothamBlack, TextSize = 16, AutoButtonColor = false, ZIndex = 11,
            })
            b:SetAttribute("ThemeRole", "Accent")
            b:SetAttribute("ThemeTextRole", "Text")
            b:SetAttribute("IgnoreTextEffect", true)
            corner(b, 11)
            return b
        end
        local menos = botonTam("-", UDim2.new(0, 9, 0.5, 0), 34)
        local mas = botonTam("+", UDim2.new(1, -101, 0.5, 0), 34)
        -- el porcentaje también es botón: tocarlo vuelve a 100%
        local valor = botonTam("100%", UDim2.new(1, -61, 0.5, 0), 52)
        valor.TextSize = 13

        local zona = mk("TextButton", {
            Parent = card, Size = UDim2.new(1, -172, 1, 0), Position = UDim2.fromOffset(57, 0),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 11,
        })
        local riel = mk("Frame", {
            Parent = zona, Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3),
            BackgroundColor3 = Theme.AccentOff, BorderSizePixel = 0, ZIndex = 10,
        })
        riel:SetAttribute("ThemeRole", "AccentOff")
        corner(riel, 999)
        local relleno = mk("Frame", {
            Parent = riel, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 11,
        })
        relleno:SetAttribute("ThemeRole", "Accent")
        corner(relleno, 999)
        local perilla = mk("Frame", {
            Parent = riel, Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 12,
        })
        corner(perilla, 999)

        local function pintar()
            local p = (actual - MIN) / (MAX - MIN)
            relleno.Size = UDim2.new(p, 0, 1, 0)
            perilla.Position = UDim2.new(p, 0, 0.5, 0)
            valor.Text = tostring(math.floor(actual * 100 + 0.5)) .. "%"
        end
        local function poner(v)
            v = math.clamp(math.floor(v / STEP + 0.5) * STEP, MIN, MAX)
            v = math.floor(v * 100 + 0.5) / 100
            if v == actual then return end
            local dif = (v - actual) / 2
            actual = v
            SavedConfig.FloatingToggleScale = v
            pintar()
            for _, child in ipairs(Window.ScreenGui:GetChildren()) do
                if child:GetAttribute("YYFloatScale") then
                    for _, s in ipairs(child:GetChildren()) do
                        if s:IsA("UIScale") then s.Scale = v end
                    end
                end
            end
            -- crecen desde el centro (así coincide con el lugar guardado por el candado) y no se salen de la pantalla
            for _, ft in ipairs(Window.FloatingToggles or {}) do
                local win = ft.Window
                if win and win.Parent and win:GetAttribute("YYFloatScale") then
                    win.Position = win.Position - UDim2.fromOffset(win.Size.X.Offset * dif, win.Size.Y.Offset * dif)
                end
                if ft.ClampPosition then pcall(ft.ClampPosition) end
            end
        end
        local function alTocar(b, fn)
            b.MouseButton1Click:Connect(function()
                playSound(Sounds.Click, 0.45)
                poner(fn())
                SaveConfig()
            end)
        end
        alTocar(menos, function() return actual - STEP end)
        alTocar(mas, function() return actual + STEP end)
        alTocar(valor, function() return 1 end)

        zona.InputBegan:Connect(function(input)
            local touch = input.UserInputType == Enum.UserInputType.Touch
            if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local scroll = page:IsA("ScrollingFrame") and page or page:FindFirstAncestorWhichIsA("ScrollingFrame")
            local scrollAntes = scroll and scroll.ScrollingEnabled
            if scroll then scroll.ScrollingEnabled = false end
            local function mover(x)
                poner(MIN + (MAX - MIN) * math.clamp((x - riel.AbsolutePosition.X) / math.max(1, riel.AbsoluteSize.X), 0, 1))
            end
            mover(input.Position.X)
            local c1, c2, c3
            local function soltar()
                if not c1 then return end
                c1:Disconnect() c2:Disconnect() c3:Disconnect()
                c1 = nil
                if scroll then scroll.ScrollingEnabled = scrollAntes end
                playSound(Sounds.Click, 0.45)
                SaveConfig()
            end
            c1 = UserInputService.InputChanged:Connect(function(i)
                if i == input or (not touch and i.UserInputType == Enum.UserInputType.MouseMovement) then mover(i.Position.X) end
            end)
            c2 = UserInputService.InputEnded:Connect(function(i)
                if i == input or (not touch and i.UserInputType == Enum.UserInputType.MouseButton1) then soltar() end
            end)
            c3 = card.Destroying:Connect(soltar)
        end)
        pintar()
    end

    -- Flotantes encima de la interfaz (pedido de Nick; por defecto SÍ): los toggles flotantes (y los que llevan slider)
    -- se dibujan arriba de la ventana; antes quedaban abajo y del slider solo se veía el texto. El ScreenGui usa
    -- ZIndexBehavior.Global, así que se le suma FLOT_Z al ZIndex de la ventanita y de todo lo de adentro (y se
    -- devuelve al apagarlo). Archivo Yin_Yang_FlotEncima.txt ("0" = por debajo, como antes).
    do
        local FLOT_FILE, FLOT_Z = "Yin_Yang_FlotEncima.txt", 300
        local flotTop = true
        pcall(function()
            if isfile and isfile(FLOT_FILE) and readfile(FLOT_FILE) == "0" then flotTop = false end
        end)
        local busy = false
        local function zfix(o)
            if not o:IsA("GuiObject") then return end
            local base = o:GetAttribute("YYBaseZ")
            if base == nil then base = o.ZIndex; o:SetAttribute("YYBaseZ", base) end
            local want = flotTop and base + FLOT_Z or base
            if o.ZIndex ~= want then busy = true; o.ZIndex = want; busy = false end
        end
        local watched = setmetatable({}, { __mode = "k" })
        local function watch(o)
            if not o:IsA("GuiObject") or watched[o] then return end
            watched[o] = true
            zfix(o)
            -- si otro código le cambia el ZIndex (por ejemplo al rearmar la píldora), ese pasa a ser su base
            o:GetPropertyChangedSignal("ZIndex"):Connect(function()
                if busy then return end
                local cur = o.ZIndex
                local base = o:GetAttribute("YYBaseZ") or cur
                local want = flotTop and base + FLOT_Z or base
                if cur ~= want then o:SetAttribute("YYBaseZ", cur); zfix(o) end
            end)
        end
        local function hook(win)
            if not win:GetAttribute("YYFloatScale") or watched[win] then return end
            watch(win)
            for _, d in ipairs(win:GetDescendants()) do watch(d) end
            win.DescendantAdded:Connect(function(d) task.defer(watch, d) end)
        end
        local function applyAll()
            for _, ch in ipairs(Window.ScreenGui:GetChildren()) do
                if ch:GetAttribute("YYFloatScale") then
                    hook(ch)
                    zfix(ch)
                    for _, d in ipairs(ch:GetDescendants()) do zfix(d) end
                end
            end
        end
        Window.ScreenGui.ChildAdded:Connect(function(ch)
            -- el atributo se pone después de crearla: se revisa al cuadro siguiente
            task.defer(function() if ch.Parent then hook(ch) end end)
        end)
        applyAll()
        AutoTabAjustes:CreateToggle("Flotantes encima de la interfaz", "Floating toggles above the UI", flotTop, function(state)
            flotTop = state and true or false
            pcall(function() if writefile then writefile(FLOT_FILE, flotTop and "1" or "0") end end)
            applyAll()
        end)
    end
    seccion("flotantes")

    RowKit.SettingsHeader(page, 131461432895733, "Estilo de pestañas", "Tab Style",
        "Por defecto usa la pestaña original. El carrusel es opcional.",
        "The original tab layout is the default. The carousel is optional.")
    RowKit.Segmented(page, {
        { key = "Original", es = "Originales", en = "Original" },
        { key = "Carousel", es = "Carrusel",   en = "Carousel" },
    }, SavedConfig.TabIconLayout or "Original", function(layoutValue)
        if Window.SetTabIconLayout then
            Window:SetTabIconLayout(layoutValue)
        end
    end)
    seccion("interfaz")

    RowKit.SettingsHeader(page, 81463911885004, "Apariencia", "Appearance")
    RowKit.InfoCard(page, {
        { "Versión", "Version", "v28 ULTRA MEJORADA", "v28 ULTRA IMPROVED" },
        { "Chat Fullscreen", "Chat Fullscreen", "ACTIVO", "ACTIVE" },
        { "Colores Dinámicos", "Dynamic Colors", "ACTIVO", "ACTIVE" },
    })
    seccion("general")

    -- ==================== OPTIMIZACIÓN ====================
    RowKit.SettingsHeader(page, "⚡", "Optimización", "Optimization",
        "Para equipos que no aguantan el script: apagá lo que da lag. Todo se guarda y se puede volver atrás.",
        "For devices that can't handle the script: turn off what causes lag. Everything is saved and reversible.")

    PerfOpt.Hooks.NoTextEffects = function()
        if Window.SetTextEffect then Window:SetTextEffect(Window.CurrentTextEffect or "Off") end
    end
    PerfOpt.Hooks.StaticBackground = function(on)
        local video = Window.BackgroundVideo
        if video then
            pcall(function()
                if on then video:Pause() elseif video.Visible then video:Play() end
            end)
        end
    end
    PerfOpt.Hooks.LiteShaders = function(on)
        local overdrive = Window.Shaders and Window.Shaders.Overdrive
        if not overdrive then return end
        if on then
            local current = overdrive.GetQuality()
            if current ~= "Lite" then PerfOpt.PrevQuality = current end
            overdrive.SetQuality("Lite")
        else
            overdrive.SetQuality(PerfOpt.PrevQuality or "Balanced")
            PerfOpt.PrevQuality = nil
        end
    end
    PerfOpt.Hooks.NoShaders = function(on)
        if on and Window.Shaders then Window.Shaders.Restore() end
    end
    -- al iniciar: shaders en Lite si quedó guardado (el resto ya se respeta solo)
    if PerfOpt.Flags.LiteShaders and Window.Shaders and Window.Shaders.Overdrive.GetQuality() ~= "Lite" then
        pcall(PerfOpt.Hooks.LiteShaders, true)
    end

    local perfToggles = {}
    local perfOrder = {}
    local function perfToggle(key, es, en)
        table.insert(perfOrder, key)
        perfToggles[key] = AutoTabAjustes:CreateToggle(es, en, PerfOpt.Flags[key], function(state)
            PerfOpt.Set(key, state)
        end)
    end

    AutoTabAjustes:CreateLabel("Interfaz", "Interface", 12)
    perfToggle("NoAnimations", "Sin animaciones de interfaz", "No interface animations")
    perfToggle("NoTextEffects", "Sin efectos de texto", "No text effects")
    perfToggle("StaticBackground", "Fondo animado quieto", "Static animated background")
    perfToggle("NoLogoAnim", "Logo flotante sin animación", "Floating logo without animation")
    perfToggle("NoHomeAvatar", "Avatar de Inicio quieto", "Still Home avatar")
    perfToggle("NoDecorAnim", "Título, banner y vistas previas quietos", "Still title, banner and previews")
    perfToggle("NoUISounds", "Sin sonidos de clic", "No click sounds")

    AutoTabAjustes:CreateLabel("Shaders", "Shaders", 12)
    perfToggle("LiteShaders", "Shaders en modo ligero", "Shaders in lite mode")
    perfToggle("NoPostFX", "Sin desenfoque, profundidad ni rayos", "No blur, depth of field or sun rays")
    perfToggle("NoShaders", "Shaders apagados (también al iniciar)", "Shaders off (also on start)")

    AutoTabAjustes:CreateLabel("Juego", "Game", 12)
    perfToggle("NoShadows", "Sin sombras del juego", "No game shadows")
    perfToggle("NoParticles", "Sin partículas, humo ni fuego", "No particles, smoke or fire")
    perfToggle("MapBoost", "Mapa liviano (sin texturas ni materiales)", "Light map (no textures or materials)")
    perfToggle("LowGraphics", "Gráficos al mínimo", "Lowest graphics")
    perfToggle("FpsCap30", "Limitar a 30 FPS (ahorro de batería)", "Cap at 30 FPS (battery saver)")
    AutoTabAjustes:CreateLabel(
        "Gráficos al mínimo y el límite de FPS dependen de tu executor: si no los permite, no hacen nada.",
        "Lowest graphics and the FPS cap depend on your executor: if it doesn't allow them, they do nothing.",
        10
    )

    local function perfSetAll(value)
        -- los sonidos se silencian primero y se devuelven al final, para no disparar 15 clics juntos
        PerfOpt.Flags.NoUISounds = true
        for _, key in ipairs(perfOrder) do
            if key ~= "NoUISounds" and PerfOpt.Flags[key] ~= value then
                PerfOpt.Set(key, value)
            end
            if perfToggles[key] then perfToggles[key].SetValue(value) end
        end
        PerfOpt.Set("NoUISounds", value)
    end
    AutoTabAjustes:CreateButton("⚡ Modo rendimiento máximo", "⚡ Maximum performance mode", function()
        perfSetAll(true)
    end)
    AutoTabAjustes:CreateButton("Volver todo a la normalidad", "Restore everything to normal", function()
        perfSetAll(false)
    end)
    seccion("rendimiento")

    -- ===== PERFILES DE CONFIGURACIÓN (pedido de un jugador: crear / guardar / cargar / auto cargar) =====
    -- Guarda el valor de todos los toggles, sliders y dropdowns de las pestañas del script (no los de Ajustes, que ya se
    -- guardan solos). Aplicar un valor es igual que tocar el control (corre su función). Todo en un archivo cifrado.
    do
        local PF = { File = "yyc/p.bin", Data = { list = {}, auto = nil }, Sel = nil, Rows = nil, Status = nil, Box = nil }
        local fs = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
        local function leer()
            if not fs then return end
            pcall(function()
                if isfile(PF.File) then
                    local d = HttpService:JSONDecode(yyXor(readfile(PF.File)))
                    if type(d) == "table" and type(d.list) == "table" then PF.Data = d end
                end
            end)
        end
        local function escribir()
            if not fs then return false end
            return pcall(function()
                if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("yyc") then makefolder("yyc") end
                writefile(PF.File, yyXor(HttpService:JSONEncode(PF.Data)))
            end)
        end
        -- controles del script en orden de creación; la clave lleva el número de repetición (hay nombres repetidos)
        local function controles()
            local out, seen = {}, {}
            for _, e in ipairs(Window._GlobalOptionRegistry or {}) do
                if e.Tab ~= AutoTabAjustes and type(e.GetValue) == "function" and type(e.SetValue) == "function"
                    and (e.Kind == "Toggle" or e.Kind == "Slider" or e.Kind == "Dropdown") and e.Holder and e.Holder.Parent then
                    local base = e.Kind .. "|" .. tostring(e.Id)
                    seen[base] = (seen[base] or 0) + 1
                    out[#out + 1] = { key = base .. "#" .. seen[base], e = e }
                end
            end
            return out
        end
        local function capturar()
            local vals, n = {}, 0
            for _, c in ipairs(controles()) do
                local ok, v = pcall(c.e.GetValue)
                local t = type(v)
                if ok and (t == "boolean" or t == "number" or t == "string") then vals[c.key] = v n = n + 1 end
            end
            return vals, n
        end
        local function setStatus(es, en)
            if PF.Status then
                PF.Status:SetAttribute("TextSpanish", es)
                PF.Status:SetAttribute("TextEnglish", en)
                PF.Status.Text = GetText(es, en)
            end
        end
        local aplicando = false
        local function aplicarValores(vals, alTerminar)
            if aplicando or type(vals) ~= "table" then return end
            aplicando = true
            task.spawn(function()
                local mute = PerfOpt.Flags.NoUISounds
                PerfOpt.Flags.NoUISounds = true
                local cambiados = 0
                for i, c in ipairs(controles()) do
                    local v = vals[c.key]
                    if v ~= nil then
                        local ok, actual = pcall(c.e.GetValue)
                        local igual = ok and (actual == v or (type(v) == "number" and type(actual) == "number" and math.abs(actual - v) < 1e-3))
                        if not igual then
                            pcall(c.e.SetValue, v)
                            cambiados = cambiados + 1
                            if cambiados % 6 == 0 then task.wait() end -- de a poco, sin trabar el juego
                        end
                    end
                end
                PerfOpt.Flags.NoUISounds = mute
                aplicando = false
                if alTerminar then alTerminar(cambiados) end
            end)
        end
        local function aplicar(nombre, silencioso)
            local p = PF.Data.list[nombre]
            aplicarValores(type(p) == "table" and p.v, function(cambiados)
                if not silencioso or cambiados > 0 then
                    setStatus("Perfil \"" .. nombre .. "\" cargado (" .. cambiados .. " cambios)", "Profile \"" .. nombre .. "\" loaded (" .. cambiados .. " changes)")
                end
            end)
        end
        -- Copia en la nube (23/12): todas las opciones del script más los flotantes que están afuera, con su lugar y su candado.
        -- Window.NubeOmitir = { ["nombre en español"] = true }: opciones que son una acción del momento y no se copian.
        local NUBE_FILE = "yyc/nube_op.json"
        function Window._NubeCapturar()
            local vals, n, omitir = {}, 0, type(Window.NubeOmitir) == "table" and Window.NubeOmitir or {}
            for _, c in ipairs(controles()) do
                local ok, v = pcall(c.e.GetValue)
                local t = type(v)
                if ok and not omitir[c.e.NameSpanish] and (t == "boolean" or t == "string" or (t == "number" and v == v and math.abs(v) < 1e15)) then
                    vals[c.key] = v
                    n = n + 1
                end
            end
            local fl, gui = {}, Window.ScreenGui
            local vp = gui.AbsoluteSize
            for id, f in pairs(Window._Flotantes or {}) do
                pcall(function()
                    local afuera, candado, win = f.Get()
                    if afuera and win and win.Parent and vp.X > 0 and vp.Y > 0 then
                        local p, s = win.AbsolutePosition - gui.AbsolutePosition, win.AbsoluteSize
                        fl[id] = { x = math.clamp((p.X + s.X / 2) / vp.X, 0, 1), y = math.clamp((p.Y + s.Y / 2) / vp.Y, 0, 1), l = candado == true }
                    end
                end)
            end
            return { v = vals, f = fl }, n
        end
        local function sacarFlotantes(fl)
            local mute = PerfOpt.Flags.NoUISounds
            PerfOpt.Flags.NoUISounds = true
            for id, p in pairs(fl) do
                pcall(function()
                    local f = (Window._Flotantes or {})[id]
                    if not f or type(p) ~= "table" or type(p.x) ~= "number" or type(p.y) ~= "number" then return end
                    if not f.Get() then f.Toggle() end
                    local _, candado, win = f.Get()
                    if not win then return end
                    local k = FloatingPillV5.ScaleBase() / 2
                    win.Position = UDim2.new(math.clamp(p.x, 0, 1), -win.Size.X.Offset * k, math.clamp(p.y, 0, 1), -win.Size.Y.Offset * k)
                    for _, ft in ipairs(Window.FloatingToggles or {}) do
                        if ft.Window == win and ft.ClampPosition then ft.ClampPosition() end
                    end
                    if (p.l == true) ~= (candado == true) then f.Lock() end
                    if p.l == true then FloatPos.Save(id, win, Window.ScreenGui) end
                end)
                task.wait()
            end
            PerfOpt.Flags.NoUISounds = mute
        end
        -- lo recuperado se aplica una sola vez: el archivo se borra antes, así una opción que falle no se repite en cada inicio
        local function nubePendiente()
            local d
            pcall(function()
                if fs and isfile(NUBE_FILE) then
                    d = HttpService:JSONDecode(readfile(NUBE_FILE))
                    if type(delfile) == "function" then delfile(NUBE_FILE) else writefile(NUBE_FILE, "{}") end
                end
            end)
            return type(d) == "table" and type(d.v) == "table" and d or nil
        end
        local function nombreValido(t)
            t = tostring(t or ""):gsub("^%s+", ""):gsub("%s+$", "")
            return t:sub(1, 24)
        end

        RowKit.SettingsHeader(page, nil, "Perfiles", "Profiles",
            "Guardá toda tu configuración del script y cargala cuando quieras",
            "Save your whole script setup and load it whenever you want")
        -- caja para el nombre (también sirve para pegar un perfil importado)
        local boxHolder = mk("Frame", { Parent = page, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Secondary, ZIndex = 9 })
        boxHolder:SetAttribute("ThemeRole", "Secondary")
        corner(boxHolder, 10)
        PF.Box = mk("TextBox", {
            Parent = boxHolder, Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1,
            Text = "", PlaceholderText = GetText("Nombre del perfil (o pegá uno exportado)", "Profile name (or paste an exported one)"),
            TextColor3 = Theme.Text, PlaceholderColor3 = Theme.TextDim, Font = Enum.Font.GothamMedium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = 10,
        })
        PF.Box:SetAttribute("ThemeTextRole", "Text")
        PF.Rows = mk("Frame", { Parent = page, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 9 })
        mk("UIListLayout", { Parent = PF.Rows, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
        local function pintar()
            for _, ch in ipairs(PF.Rows:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
            local nombres = {}
            for n in pairs(PF.Data.list) do nombres[#nombres + 1] = n end
            table.sort(nombres, function(a, b) return (PF.Data.list[a].t or 0) > (PF.Data.list[b].t or 0) end)
            if #nombres == 0 then
                local l = mk("TextLabel", { Parent = PF.Rows, Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, ZIndex = 10,
                    Text = GetText("Todavía no hay perfiles: escribí un nombre y tocá Guardar.", "No profiles yet: type a name and tap Save."),
                    TextColor3 = Theme.TextDim, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left })
                l:SetAttribute("ThemeTextRole", "TextDim")
            end
            for i, n in ipairs(nombres) do
                local p = PF.Data.list[n]
                local sel = PF.Sel == n
                local b = mk("TextButton", { Parent = PF.Rows, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 40), Text = "", AutoButtonColor = false,
                    BackgroundColor3 = sel and Theme.Accent or Theme.Secondary, BackgroundTransparency = sel and 0.75 or 0, ZIndex = 10 })
                b:SetAttribute("ThemeRole", sel and "Accent" or "Secondary")
                corner(b, 10)
                stroke(b, sel and Theme.Accent or Theme.Stroke, sel and 1.4 or 1, sel and 0.2 or 0.6)
                local t1 = mk("TextLabel", { Parent = b, Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -24, 0, 18), BackgroundTransparency = 1, ZIndex = 11,
                    Text = (PF.Data.auto == n and "⭐ " or "") .. n, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
                t1:SetAttribute("ThemeTextRole", "Text")
                local fecha = p.t and os.date("%d/%m %H:%M", p.t) or ""
                local t2 = mk("TextLabel", { Parent = b, Position = UDim2.fromOffset(12, 21), Size = UDim2.new(1, -24, 0, 14), BackgroundTransparency = 1, ZIndex = 11,
                    Text = fecha .. " · " .. tostring(p.n or 0) .. GetText(" opciones", " options") .. (PF.Data.auto == n and GetText(" · se carga al iniciar", " · loads on start") or ""),
                    TextColor3 = Theme.TextDim, Font = Enum.Font.GothamMedium, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left })
                t2:SetAttribute("ThemeTextRole", "TextDim")
                b.MouseButton1Click:Connect(function()
                    playSound(Sounds.Click, 0.4)
                    PF.Sel = n
                    PF.Box.Text = n
                    pintar()
                end)
            end
        end
        PF.Status = AutoTabAjustes:CreateLabel("Elegí un perfil de la lista o creá uno nuevo.", "Pick a profile from the list or create a new one.", 11)
        local function elegido()
            local n = nombreValido(PF.Box.Text)
            if n ~= "" and PF.Data.list[n] then return n end
            return PF.Sel
        end
        AutoTabAjustes:CreateButton("💾 Guardar / crear perfil", "💾 Save / create profile", function()
            local n = nombreValido(PF.Box.Text)
            if n == "" or n:sub(1, 1) == "{" then n = PF.Sel end
            if not n or n == "" then setStatus("Escribí un nombre primero.", "Type a name first.") return end
            local vals, cnt = capturar()
            PF.Data.list[n] = { t = os.time(), n = cnt, v = vals }
            PF.Sel = n
            if escribir() then
                setStatus("Guardado \"" .. n .. "\" (" .. cnt .. " opciones)", "Saved \"" .. n .. "\" (" .. cnt .. " options)")
            else
                setStatus("Tu ejecutor no puede guardar archivos: dura hasta que cierres el juego.", "Your executor can't save files: it lasts until you close the game.")
            end
            pintar()
        end)
        AutoTabAjustes:CreateButton("📂 Cargar perfil", "📂 Load profile", function()
            local n = elegido()
            if not n then setStatus("Elegí un perfil de la lista.", "Pick a profile from the list.") return end
            setStatus("Cargando \"" .. n .. "\"...", "Loading \"" .. n .. "\"...")
            aplicar(n)
        end)
        AutoTabAjustes:CreateButton("⭐ Cargar este al iniciar (activar / quitar)", "⭐ Load this on start (on / off)", function()
            local n = elegido()
            if not n then setStatus("Elegí un perfil de la lista.", "Pick a profile from the list.") return end
            if PF.Data.auto == n then
                PF.Data.auto = nil
                setStatus("Ya no se carga ningún perfil al iniciar.", "No profile loads on start now.")
            else
                PF.Data.auto = n
                setStatus("\"" .. n .. "\" se va a cargar solo al ejecutar el script.", "\"" .. n .. "\" will load by itself when you run the script.")
            end
            escribir()
            pintar()
        end)
        AutoTabAjustes:CreateButton("📋 Exportar (copiar)", "📋 Export (copy)", function()
            local n = elegido()
            if not n then setStatus("Elegí un perfil de la lista.", "Pick a profile from the list.") return end
            local ok = pcall(function()
                setclipboard(HttpService:JSONEncode({ yyp = 1, name = n, v = PF.Data.list[n].v }))
            end)
            if ok then setStatus("Copiado. Pasalo a quien quieras: lo pega en la caja y toca Importar.", "Copied. Share it: they paste it in the box and tap Import.")
            else setStatus("Tu ejecutor no permite copiar.", "Your executor can't copy.") end
        end)
        AutoTabAjustes:CreateButton("📥 Importar (pegado en la caja)", "📥 Import (pasted in the box)", function()
            local ok, d = pcall(function() return HttpService:JSONDecode(PF.Box.Text) end)
            if not ok or type(d) ~= "table" or d.yyp ~= 1 or type(d.v) ~= "table" then
                setStatus("Pegá en la caja un perfil exportado y tocá Importar.", "Paste an exported profile in the box and tap Import.")
                return
            end
            local base = nombreValido(d.name)
            if base == "" then base = "Importado" end
            local n, k = base, 1
            while PF.Data.list[n] do k = k + 1 n = base:sub(1, 20) .. " " .. k end
            local cnt = 0
            for _ in pairs(d.v) do cnt = cnt + 1 end
            PF.Data.list[n] = { t = os.time(), n = cnt, v = d.v }
            PF.Sel = n
            PF.Box.Text = n
            escribir()
            setStatus("Importado como \"" .. n .. "\". Tocá Cargar para usarlo.", "Imported as \"" .. n .. "\". Tap Load to use it.")
            pintar()
        end)
        local borrarPend = nil
        AutoTabAjustes:CreateButton("🗑 Borrar perfil (tocá 2 veces)", "🗑 Delete profile (tap twice)", function()
            local n = elegido()
            if not n then setStatus("Elegí un perfil de la lista.", "Pick a profile from the list.") return end
            if borrarPend ~= n then
                borrarPend = n
                setStatus("Tocá Borrar otra vez para borrar \"" .. n .. "\".", "Tap Delete again to delete \"" .. n .. "\".")
                task.delay(4, function() if borrarPend == n then borrarPend = nil end end)
                return
            end
            borrarPend = nil
            PF.Data.list[n] = nil
            if PF.Data.auto == n then PF.Data.auto = nil end
            PF.Sel = nil
            PF.Box.Text = ""
            escribir()
            setStatus("Borrado \"" .. n .. "\".", "Deleted \"" .. n .. "\".")
            pintar()
        end)
        seccion("perfiles")
        leer()
        pintar()
        -- auto cargar: el script crea sus opciones mientras carga; se espera a que dejen de aparecer (5 s quietas)
        local pendiente = nubePendiente()
        task.spawn(function()
            local auto = PF.Data.auto and PF.Data.list[PF.Data.auto] and PF.Data.auto
            if not auto and not pendiente then return end
            local last, quietSince, t0 = -1, os.clock(), os.clock()
            while os.clock() - t0 < 90 do
                local n = #(Window._GlobalOptionRegistry or {})
                if n ~= last then last, quietSince = n, os.clock() end
                if os.clock() - quietSince >= 5 and n > 0 then break end
                task.wait(0.5)
            end
            if pendiente then
                aplicarValores(pendiente.v, function()
                    if type(pendiente.f) == "table" then sacarFlotantes(pendiente.f) end
                end)
                return
            end
            PF.Sel = auto
            aplicar(auto, true)
        end)
    end

    -- ===== RESTABLECER (20/12, pedido de Nick): borra los archivos guardados y cierra la ventana; al volver a ejecutar
    -- el script todo arranca como viene de fabrica. Un solo boton (Nick: "solo el que resetea todo"), se confirma tocando
    -- 2 veces. Borra lo de la libreria (tema, efecto, favoritos, teclas, plataforma, tamaño, nieve, animacion, 3D) y los
    -- archivos que el script agregue en Window.ResetFiles.Stats (valores de sus toggles y sliders, etc.).
    do
        Window.ResetFiles = Window.ResetFiles or { Stats = {}, Config = {} }
        for _, f in ipairs({ ConfigFile, "Yin_Yang_Snow.txt", "Yin_Yang_TabAnim.txt", "Yin_Yang_3D.txt" }) do
            table.insert(Window.ResetFiles.Config, f)
        end
        RowKit.SettingsHeader(page, 76854672555792, "Restablecer", "Reset", "Volver a como viene de fábrica", "Back to factory defaults")
        local status = AutoTabAjustes:CreateLabel("Tocá un botón 2 veces para confirmar.", "Tap a button twice to confirm.", 11)
        local function setStatus(es, en)
            if status then
                status:SetAttribute("TextSpanish", es)
                status:SetAttribute("TextEnglish", en)
                status.Text = GetText(es, en)
            end
        end
        local pendiente = nil
        local function restablecer(cual, es, en)
            if pendiente ~= cual then
                pendiente = cual
                setStatus("Tocá otra vez para restablecer " .. es .. ".", "Tap again to reset " .. en .. ".")
                task.delay(4, function() if pendiente == cual then pendiente = nil end end)
                return
            end
            pendiente = nil
            local borrados = 0
            for _, lista in ipairs({ Window.ResetFiles.Config, Window.ResetFiles.Stats }) do
                for _, f in ipairs(lista or {}) do
                    pcall(function()
                        if type(isfile) == "function" and isfile(f) then
                            if type(delfile) == "function" then delfile(f) else writefile(f, "") end
                            borrados = borrados + 1
                        end
                    end)
                end
            end
            setStatus("Listo (" .. borrados .. " archivos). Se cierra la ventana: volvé a ejecutar el script.",
                "Done (" .. borrados .. " files). The window will close: run the script again.")
            -- se cierra para que nada vuelva a guardar los valores viejos antes de reiniciar
            task.delay(2.5, function() pcall(function() Window:Destroy() end) end)
        end
        AutoTabAjustes:CreateButton("Restablecer todo de fábrica (tocá 2 veces)", "Factory reset everything (tap twice)", function()
            restablecer("Todo", "todo", "everything")
        end)
        seccion("perfiles")
    end

    -- Barra de secciones arriba de Ajustes. Lo que se agregue después (avisos al tocar algo) va a la sección abierta.
    if type(AutoTabAjustes.CreateSegments) == "function" then
        local ok, seg = pcall(AutoTabAjustes.CreateSegments, AutoTabAjustes, {
            { Id = "general",     Es = "General",     En = "General"     },
            { Id = "interfaz",    Es = "Interfaz",    En = "Interface"   },
            { Id = "flotantes",   Es = "Flotantes",   En = "Floating"    },
            { Id = "rendimiento", Es = "Rendimiento", En = "Performance" },
            { Id = "perfiles",    Es = "Perfiles",    En = "Profiles"    },
        }, function(ch) return ch:GetAttribute("YYAjSec") end)
        if ok and type(seg) == "table" then
            page.ChildAdded:Connect(function(ch)
                if ch:IsA("GuiObject") and ch ~= seg.Bar and ch:GetAttribute("YYAjSec") == nil then
                    ch:SetAttribute("YYAjSec", seg.GetSelected())
                end
            end)
        end
    end
end