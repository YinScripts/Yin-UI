-- CONFIGURACIÓN EN LA NUBE (23/12, idea de Nick): tarjeta al final de Inicio. Sube los archivos donde el script guarda lo que
-- cada usuario configura y los baja en otro celular. El ID de Roblox no prueba nada (se puede inventar), así que la copia se
-- protege con un código: se guarda solo en este equipo (yyc/nube.json) y en el servidor queda nada más que su hash.
-- No hace ningún pedido al servidor hasta que se toca un botón.
;(function()
    local okNube, errNube = pcall(function()
        local cfgCom = type(options) == "table" and type(options.Comunidad) == "table" and options.Comunidad or {}
        local API = cfgCom.apiUrl or "https://yin-comunidad-api.pixel-aventura.workers.dev"
        local req = cfgCom.request or (syn and syn.request) or (http and http.request) or fluxus_request or http_request or request
        local fs = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
        local uid = tostring(LocalPlayer.UserId)
        local KEYFILE = "yyc/nube.json"
        local MAX = 190000
        local OK, BAD, WARN = Color3.fromRGB(70, 210, 120), Color3.fromRGB(240, 85, 85), Color3.fromRGB(240, 190, 60)

        -- Archivos que entran en la copia: los del botón Restablecer (Window.ResetFiles) más estos. Nada fuera de la lista se lee
        -- ni se escribe. Afuera a propósito: keys, premium, tokens de Comunidad, chat, cachés, sonidos e imágenes.
        local EXTRA = {
            "Yin_Yang_Config.txt", "Yin_Yang_Lang.txt", "Yin_Yang_FloatPos.json", "Yin_Yang_Recientes.txt",
            "yin_yang_custom_themes.json", "yin_yang_custom_logos.json", "yin_yang_float_studio.json",
            "YinYang_Optimizacion.json", "YinYang_Shader_Autosave.json", "YinYang_Spotify_MySongs.json",
            "YinYang_CustomStickers.json", "YinYang_Perfiles.json", "YinYang_UnlockSlots7a12.json", "yyc/p.bin",
            "Yin_Yang_FlotEncima.txt", "Yin_Yang_NavidadOnce.txt", "yin_yang_community_toggles.json",
        }
        -- las opciones en vivo y los flotantes que están afuera (ver Window._NubeCapturar en Perfiles)
        local OPCIONES = "yyc/nube_op.json"
        local function esHitbox(f) return #f <= 80 and f:match("^YinYang_Hitbox_[%w_%-]+%.json$") ~= nil end
        -- botones del juego movidos: van en píxeles, solo se recuperan si la pantalla es del mismo tamaño
        local POSICIONES = { ["YinYang_BotonesMovidos.json"] = true }
        local function permitidos()
            local list, seen = {}, {}
            local function add(f)
                if type(f) == "string" and not seen[f] then seen[f] = true list[#list + 1] = f end
            end
            for _, f in ipairs(EXTRA) do add(f) end
            local rf = type(Window.ResetFiles) == "table" and Window.ResetFiles or {}
            for _, l in ipairs({ rf.Config or {}, rf.Stats or {} }) do
                for _, f in ipairs(l) do add(f) end
            end
            return list, seen
        end
        local function pantalla()
            local cam = workspace.CurrentCamera
            local v = cam and cam.ViewportSize
            return v and (math.floor(v.X + 0.5) .. "x" .. math.floor(v.Y + 0.5)) or ""
        end
        -- "t" = texto tal cual; "x" = archivo cifrado de la librería, viaja como texto
        local function juntar()
            pcall(SaveConfig)
            local files, n, bytes, opciones = {}, 0, 0, 0
            local lista = permitidos()
            -- hitbox guardadas con Hitbox Studio (una por mapa)
            pcall(function()
                local k = 0
                for _, p in ipairs(listfiles("")) do
                    local f = tostring(p):match("[^/\\]+$")
                    if f and k < 12 and esHitbox(f) then k = k + 1 lista[#lista + 1] = f end
                end
            end)
            for _, f in ipairs(lista) do
                pcall(function()
                    if not isfile(f) then return end
                    local s = readfile(f)
                    if type(s) ~= "string" or s == "" then return end
                    local bin = f:sub(-4) == ".bin"
                    if bin then s = yyXor(s) end
                    if type(s) ~= "string" or not utf8.len(s) then return end
                    if esHitbox(f) and bytes + #s > 120000 then return end
                    files[f] = (bin and "x" or "t") .. s
                    n = n + 1
                    bytes = bytes + #s
                end)
            end
            pcall(function()
                local d, c = Window._NubeCapturar()
                if c > 0 then
                    local s = HttpService:JSONEncode(d)
                    files[OPCIONES] = "t" .. s
                    n, bytes, opciones = n + 1, bytes + #s, c
                end
            end)
            files["pantalla"] = "t" .. pantalla()
            return files, n, bytes, opciones
        end
        local function escribir(files)
            local _, ok = permitidos()
            local otra = files["pantalla"] ~= "t" .. pantalla()
            local n = 0
            pcall(function()
                if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("yyc") then makefolder("yyc") end
            end)
            for f, v in pairs(files) do
                if (ok[f] or f == OPCIONES or esHitbox(f)) and type(v) == "string" and #v > 1 and not (otra and POSICIONES[f]) then
                    local s = v:sub(2)
                    if v:sub(1, 1) == "x" then s = yyXor(s) end
                    if s and pcall(writefile, f, s) then n = n + 1 end
                end
            end
            return n
        end

        -- lo que este equipo sabe de la copia: { [userId] = { key, t, n, ajeno } }
        local todos = {}
        pcall(function()
            if fs and isfile(KEYFILE) then
                local d = HttpService:JSONDecode(readfile(KEYFILE))
                if type(d) == "table" then todos = d end
            end
        end)
        local yo = type(todos[uid]) == "table" and todos[uid] or {}
        local function guardarYo()
            todos[uid] = yo
            return pcall(function()
                if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("yyc") then makefolder("yyc") end
                writefile(KEYFILE, HttpService:JSONEncode(todos))
            end)
        end
        -- devuelve codigoHTTP, tabla
        local function pedir(accion, body)
            body.userId = uid
            local ok, res = pcall(req, { Url = API .. "/config/" .. accion, Method = "POST",
                Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode(body) })
            if not ok or type(res) ~= "table" then return 0, {} end
            local okJ, d = pcall(function() return HttpService:JSONDecode(res.Body or "") end)
            return tonumber(res.StatusCode or res.Status or 0) or 0, okJ and type(d) == "table" and d or {}
        end

        -- ===== interfaz =====
        local card = mk("Frame", { Parent = AutoTabInicio.Page, Name = "NubeConfig", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Secondary, BackgroundTransparency = 0.5, BorderSizePixel = 0, LayoutOrder = 100000, ZIndex = 9 })
        card:SetAttribute("ThemeRole", "Secondary")
        corner(card, 14)
        stroke(card, Theme.Stroke, 1, 0.5)
        mk("UIPadding", { Parent = card, PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
        mk("UIListLayout", { Parent = card, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
        local head = RowKit.SettingsHeader(card, "☁", "Configuración en la nube", "Cloud config",
            "Guardá todo lo que configuraste y recuperalo en cualquier celular", "Save everything you set up and get it back on any device")
        head.LayoutOrder = 1

        local status = mk("TextLabel", { Parent = card, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
            Text = "", TextColor3 = Theme.TextDim, Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
        local function say(es, en, color)
            status:SetAttribute("TextSpanish", es)
            status:SetAttribute("TextEnglish", en)
            status:SetAttribute("ThemeTextRole", (not color) and "TextDim" or nil)
            status.TextColor3 = color or Theme.TextDim
            status.Text = GetText(es, en)
        end
        local function fila(orden)
            local f = mk("Frame", { Parent = card, LayoutOrder = orden, Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, ZIndex = 9 })
            return f
        end
        local function boton(parent, es, en, x, w, principal, fn)
            local b = mk("TextButton", { Parent = parent, Position = UDim2.new(x, x > 0 and 4 or 0, 0, 0), Size = UDim2.new(w, w < 1 and -4 or 0, 1, 0), AutoButtonColor = false,
                BackgroundColor3 = principal and Theme.Accent or Theme.Secondary, BorderSizePixel = 0, Text = GetText(es, en),
                TextColor3 = principal and (Theme.AccentText or Theme.Background) or Theme.Text, Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true, ZIndex = 10 })
            b:SetAttribute("ThemeRole", principal and "Accent" or "Secondary")
            b:SetAttribute("ThemeTextRole", principal and "AccentText" or "Text")
            b:SetAttribute("TextSpanish", es)
            b:SetAttribute("TextEnglish", en)
            corner(b, 10)
            if not principal then stroke(b, Theme.Stroke, 1, 0.4) end
            b.MouseButton1Click:Connect(function()
                playSound(Sounds.Click, 0.5)
                fn()
            end)
            return b
        end
        local function poner(b, es, en)
            b:SetAttribute("TextSpanish", es)
            b:SetAttribute("TextEnglish", en)
            b.Text = GetText(es, en)
        end

        local filaPrincipal, filaCodigo, filaCaja, filaUsar = fila(3), fila(4), fila(5), fila(6)
        local caja, usarBtn, perdiBtn
        local nonce = nil
        local ocupado = false
        local function correr(fn)
            if ocupado then return end
            ocupado = true
            task.spawn(function()
                local ok, e = pcall(fn)
                ocupado = false
                if not ok then
                    warn("[Nube] " .. tostring(e))
                    say("Algo falló. Probá de nuevo.", "Something went wrong. Try again.", BAD)
                end
            end)
        end
        local function fallo(code)
            if code == 0 then say("Sin conexión con la nube. Probá de nuevo.", "No connection to the cloud. Try again.", BAD)
            elseif code == 429 then say("Demasiados intentos. Esperá unos minutos.", "Too many tries. Wait a few minutes.", BAD)
            elseif code == 413 then say("Tu configuración es demasiado grande. Borrá perfiles o temas que no uses.", "Your config is too big. Delete profiles or themes you don't use.", BAD)
            else say("La nube no respondió bien (" .. code .. "). Probá más tarde.", "The cloud didn't answer properly (" .. code .. "). Try later.", BAD) end
        end
        -- "hace 5 min": la hora local no sirve porque algunos ejecutores informan otra zona horaria
        local function cuando(t, en)
            local m = math.max(0, math.floor((os.time() - (tonumber(t) or 0)) / 60))
            if m < 1 then return en and "just now" or "recién" end
            local n, es, ing = m, "min", "min"
            if m >= 2880 then n, es, ing = math.floor(m / 1440), "días", "days"
            elseif m >= 60 then n, es, ing = math.floor(m / 60), "h", "h" end
            return en and (n .. " " .. ing .. " ago") or ("hace " .. n .. " " .. es)
        end
        local function abrirCodigo(si)
            filaCaja.Visible = si
            filaUsar.Visible = si
            if not si then
                nonce = nil
                if perdiBtn then poner(perdiBtn, "Perdí mi código", "I lost my code") end
            end
        end
        local function pintar()
            filaCodigo.Visible = true
            for _, b in ipairs(filaCodigo:GetChildren()) do
                if b:IsA("TextButton") then
                    local propio = b.Name == "ConCodigo"
                    b.Visible = propio == (yo.key ~= nil)
                end
            end
        end
        local function resumen()
            if not fs or type(req) ~= "function" then
                say("Tu ejecutor no permite guardar archivos o conectarse, así que esta opción no funciona acá.", "Your executor can't save files or connect, so this option doesn't work here.", WARN)
            elseif yo.key and yo.t then
                say("Última copia: " .. cuando(yo.t) .. " · " .. tostring(yo.n or 0) .. " opciones", "Last backup: " .. cuando(yo.t, true) .. " · " .. tostring(yo.n or 0) .. " options")
            else
                say("Todavía no guardaste nada desde este celular.", "You haven't saved anything from this device yet.")
            end
        end

        local avisoPisar = false
        boton(filaPrincipal, "Guardar en la nube", "Save to cloud", 0, 0.5, true, function()
            if not fs or type(req) ~= "function" then return resumen() end
            -- recién puso el código en un celular nuevo: guardar ahora borraría su copia con una configuración vacía
            if yo.ajeno and not avisoPisar then
                avisoPisar = true
                say("Ojo: todavía no recuperaste tu copia acá. Si guardás ahora, la reemplazás. Tocá Guardar otra vez para confirmar.",
                    "Careful: you haven't restored your backup here yet. Saving now replaces it. Tap Save again to confirm.", WARN)
                task.delay(6, function() avisoPisar = false end)
                return
            end
            correr(function()
                say("Guardando...", "Saving...")
                task.wait(0.8) -- el script escribe sus archivos con una pequeña espera
                local files, n, bytes, cant = juntar()
                if n == 0 then return say("No hay nada configurado para guardar.", "There's nothing set up to save.", WARN) end
                if bytes > MAX then return fallo(413) end
                local code, d = pedir("save", { key = yo.key, files = files, options = cant })
                if d.saved then
                    local nueva = type(d.key) == "string"
                    if nueva then yo.key = d.key end
                    yo.t, yo.n, yo.ajeno = d.updatedAt or os.time(), cant, nil
                    local anotado = guardarYo()
                    abrirCodigo(false)
                    pintar()
                    if nueva then
                        if not anotado then caja.Text = yo.key abrirCodigo(true) end
                        if type(setclipboard) == "function" and pcall(setclipboard, yo.key) then
                            say("Guardado. Tu código ya está copiado: " .. yo.key .. ". Pegalo en un lugar seguro, lo vas a necesitar en otro celular.",
                                "Saved. Your code is already copied: " .. yo.key .. ". Paste it somewhere safe, you'll need it on another device.", OK)
                        else
                            say("Guardado. Tu código es " .. yo.key .. ". Copialo y guardalo: lo vas a necesitar en otro celular.",
                                "Saved. Your code is " .. yo.key .. ". Copy it and keep it: you'll need it on another device.", OK)
                        end
                    else
                        say("Guardado: " .. cuando(yo.t) .. " · " .. cant .. " opciones", "Saved: " .. cuando(yo.t, true) .. " · " .. cant .. " options", OK)
                    end
                elseif d.needKey then
                    yo.key = nil
                    pintar()
                    abrirCodigo(true)
                    say("Ya tenés una copia guardada desde otro celular. Poné tu código para usarla.", "You already have a backup from another device. Enter your code to use it.", WARN)
                else
                    fallo(code)
                end
            end)
        end)

        local confirmar = false
        boton(filaPrincipal, "Recuperar", "Restore", 0.5, 0.5, false, function()
            if not fs or type(req) ~= "function" then return resumen() end
            if not yo.key then
                abrirCodigo(true)
                return say("Poné el código que te dio el script cuando guardaste.", "Enter the code the script gave you when you saved.")
            end
            if not confirmar then
                confirmar = true
                say("Se reemplaza lo que tenés ahora por la copia" .. (yo.t and " (" .. cuando(yo.t) .. ")" or "") .. ". Tocá Recuperar otra vez.",
                    "This replaces your current setup with the backup" .. (yo.t and " (" .. cuando(yo.t, true) .. ")" or "") .. ". Tap Restore again.", WARN)
                task.delay(6, function() confirmar = false end)
                return
            end
            confirmar = false
            correr(function()
                say("Recuperando...", "Restoring...")
                local code, d = pedir("load", { key = yo.key })
                if d.needKey then
                    yo.key = nil
                    pintar()
                    abrirCodigo(true)
                    return say("Ese código ya no sirve. Poné el nuevo.", "That code no longer works. Enter the new one.", BAD)
                elseif code == 404 then
                    return say("No hay ninguna copia tuya en la nube.", "There's no backup of yours in the cloud.", WARN)
                elseif type(d.files) ~= "table" then
                    return fallo(code)
                end
                local n = escribir(d.files)
                if n == 0 then return say("No se pudo escribir la configuración en este celular.", "Couldn't write the config on this device.", BAD) end
                yo.t, yo.n, yo.ajeno = d.updatedAt, d.options, nil
                guardarYo()
                say("Listo. Se cierra la ventana: volvé a ejecutar el script y va a estar todo como lo dejaste.",
                    "Done. The window will close: run the script again and everything will be as you left it.", OK)
                task.wait(3)
                pcall(function() Window:Destroy() end)
                -- por si algo guardó los valores viejos mientras se cerraba
                for _ = 1, 2 do escribir(d.files) task.wait(1) end
            end)
        end)

        local copiar
        copiar = boton(filaCodigo, "Copiar mi código", "Copy my code", 0, 1, false, function()
            if type(setclipboard) == "function" and pcall(setclipboard, yo.key) then
                say("Código copiado. No se lo pases a nadie: con él pueden ver y cambiar tu copia.", "Code copied. Don't share it: whoever has it can see and change your backup.", OK)
            else
                say("Tu código: " .. tostring(yo.key), "Your code: " .. tostring(yo.key), OK)
            end
        end)
        copiar.Name = "ConCodigo"
        boton(filaCodigo, "Ya tengo un código", "I already have a code", 0, 1, false, function()
            abrirCodigo(not filaCaja.Visible)
        end)

        filaCaja.BackgroundTransparency = 0.2
        filaCaja.BackgroundColor3 = Theme.Background
        filaCaja:SetAttribute("ThemeRole", "Background")
        corner(filaCaja, 10)
        caja = mk("TextBox", { Parent = filaCaja, Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = "",
            PlaceholderText = "YIN-XXXX-XXXX-XXXX", TextColor3 = Theme.Text, PlaceholderColor3 = Theme.TextDim, Font = Enum.Font.GothamMedium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = 10 })
        caja:SetAttribute("ThemeTextRole", "Text")
        caja:SetAttribute("IgnoreTextEffect", true)

        local function aceptar(key, es, en)
            local code, d = pedir("status", { key = key })
            if d.owner then
                yo.key, yo.t, yo.n, yo.ajeno = key, d.updatedAt, d.options, true
                guardarYo()
                caja.Text = ""
                abrirCodigo(false)
                pintar()
                say(es .. " Copia: " .. cuando(yo.t) .. " · " .. tostring(yo.n or 0) .. " opciones. Tocá Recuperar.",
                    en .. " Backup: " .. cuando(yo.t, true) .. " · " .. tostring(yo.n or 0) .. " options. Tap Restore.", OK)
            elseif code ~= 200 then fallo(code)
            elseif d.exists then say("Código incorrecto. Fijate que esté completo.", "Wrong code. Check that it's complete.", BAD)
            else say("No hay ninguna copia tuya en la nube.", "There's no backup of yours in the cloud.", WARN) end
        end
        usarBtn = boton(filaUsar, "Usar código", "Use code", 0, 0.5, true, function()
            if type(req) ~= "function" then return resumen() end
            local k = caja.Text:upper():gsub("%s", "")
            if #k < 12 then return say("Pegá tu código en la caja.", "Paste your code in the box.", WARN) end
            correr(function()
                say("Revisando...", "Checking...")
                aceptar(k, "Código correcto.", "Code accepted.")
            end)
        end)
        -- sin código: una frase en el perfil de Roblox demuestra que la cuenta es suya
        perdiBtn = boton(filaUsar, "Perdí mi código", "I lost my code", 0.5, 0.5, false, function()
            if type(req) ~= "function" then return resumen() end
            correr(function()
                if not nonce then
                    say("Preparando...", "Getting ready...")
                    local code, d = pedir("recover", {})
                    if type(d.phrase) ~= "string" then
                        if code == 404 then return say("No hay ninguna copia tuya en la nube.", "There's no backup of yours in the cloud.", WARN) end
                        return fallo(code)
                    end
                    nonce = d.nonce
                    caja.Text = d.phrase
                    pcall(function() setclipboard(d.phrase) end)
                    poner(perdiBtn, "Ya la puse", "It's there")
                    say("Poné esta frase en \"Sobre mí\" de tu perfil de Roblox, guardá y volvé a tocar \"Ya la puse\". Después la podés borrar. Vence en 20 minutos.",
                        "Put this phrase in the \"About\" section of your Roblox profile, save it and tap \"It's there\". You can remove it afterwards. It expires in 20 minutes.")
                    return
                end
                say("Mirando tu perfil...", "Checking your profile...")
                local code, d = pedir("recover/check", { nonce = nonce })
                if d.verified and type(d.key) == "string" then
                    nonce = nil
                    poner(perdiBtn, "Perdí mi código", "I lost my code")
                    yo.key = d.key
                    guardarYo()
                    if type(setclipboard) == "function" and pcall(setclipboard, d.key) then
                        aceptar(d.key, "Cuenta verificada. Tu código nuevo ya está copiado.", "Account verified. Your new code is already copied.")
                    else
                        aceptar(d.key, "Cuenta verificada, tenés un código nuevo.", "Account verified, you have a new code.")
                    end
                elseif code == 200 then
                    say("Todavía no veo la frase en tu perfil. Roblox puede tardar un minuto en mostrarla.", "I can't see the phrase in your profile yet. Roblox can take a minute to show it.", WARN)
                elseif code == 410 then
                    nonce = nil
                    poner(perdiBtn, "Perdí mi código", "I lost my code")
                    say("La frase venció. Tocá \"Perdí mi código\" para pedir otra.", "The phrase expired. Tap \"I lost my code\" to get another.", WARN)
                else
                    fallo(code)
                end
            end)
        end)

        abrirCodigo(false)
        pintar()
        resumen()
    end)
    if not okNube then warn("[Nube] " .. tostring(errNube)) end
end)()
