-- RecompLogica (ModuleScript de RunNextMenu, carpeta Modulos; v243): actualizar, mostrar, ocultar, RN.resumenMostrar / RN.resumenOcultar y el remote RunNextResumen.
-- Panel de recompensas de fin de ronda (v238), movido del cuerpo de RunNextMenu a modulos de max. 300 lineas (regla de v118) para dejar margen
-- bajo el tope de 200000 caracteres por script. Mismo codigo; solo cambia que lo compartido entre modulos va en la tabla P (P.gen, P.grupoActual).
return function(P)
    local RN, LP = P.RN, P.LP
    local AMBAR, BLANCO, GRIS, MEDALLAS, TS, VERDE, borde, cerrar = P.AMBAR, P.BLANCO, P.GRIS, P.MEDALLAS, P.TS, P.VERDE, P.borde, P.cerrar
    local colorResultado, confeti, contar, detalle, escala, filas, formatoTiempo, grupos = P.colorResultado, P.confeti, P.contar, P.detalle, P.escala, P.filas, P.formatoTiempo, P.grupos
    local lugar, numTween, numeros, panel, prefijos, resEscala, resultado, tiempoVal = P.lugar, P.numTween, P.numeros, P.panel, P.prefijos, P.resEscala, P.resultado, P.tiempoVal
    local titulo, valores = P.titulo, P.valores
    local limpia = false -- ronda sin derribos (para el confeti)
    local function actualizar(conRetardo)
        local yo = nil
        local todos = {}
        for _, e in ipairs(RN.resumenes) do
            table.insert(todos, e)
            if e.uid == LP.UserId then yo = e end
        end
        table.sort(todos, function(a, b)
            if (a.dinero or 0) ~= (b.dinero or 0) then return (a.dinero or 0) > (b.dinero or 0) end
            return (a.xp or 0) > (b.xp or 0)
        end)
        local miPuesto = nil
        for r, e in ipairs(todos) do
            if e == yo then miPuesto = r end
        end
        -- cabecera
        limpia = false
        if yo then
            resultado.Text = "SURVIVED"
            local d = yo.derribos or 0
            local puestoTxt = miPuesto and ("   |   " .. lugar(miPuesto) .. " of " .. tostring(#todos)) or ""
            if d > 0 then
                colorResultado(BLANCO)
                detalle.Text = "Knocked down " .. tostring(d) .. ((d == 1) and " time" or " times") .. puestoTxt
            else
                colorResultado(BLANCO)
                limpia = true
                detalle.Text = "Clean run  -  no knockdowns" .. puestoTxt
            end
            tiempoVal.Text = formatoTiempo(yo.seg)
        else
            resultado.Text = "RESULTS"
            colorResultado(BLANCO)
            detalle.Text = "Waiting for your results"
            tiempoVal.Text = "--:--"
        end
        -- tarjetas (los numeros suben)
        local yo2 = yo or {}
        contar(1, yo2.dinero or 0, conRetardo)
        contar(2, yo2.xp or 0, conRetardo)
        contar(3, yo2.derribos or 0, conRetardo)
        -- tabla: los 5 primeros por dinero; si tu lugar es mayor a 5, tu fila ocupa la ultima
        local mostrarLista = {}
        for r = 1, math.min(5, #todos) do mostrarLista[r] = {e = todos[r], rank = r} end
        if yo and miPuesto and miPuesto > 5 then mostrarLista[5] = {e = yo, rank = miPuesto} end
        for f = 1, 5 do
            local it = mostrarLista[f]
            local c = filas[f]
            if it then
                local e = it.e
                local soyYo = (e.uid == LP.UserId)
                local med = MEDALLAS[it.rank]
                c.lugar.Text = lugar(it.rank)
                c.lugar.TextColor3 = med and Color3.fromRGB(24, 22, 18) or BLANCO
                c.pildora.BackgroundColor3 = med or Color3.fromRGB(60, 62, 78)
                c.nombre.Text = tostring(e.nombre or "?")
                c.dinero.Text = "+" .. tostring(e.dinero or 0)
                c.xp.Text = "+" .. tostring(e.xp or 0)
                c.kd.Text = tostring(e.derribos or 0)
                c.foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(e.uid) .. "&w=48&h=48"
                c.foto.Visible = true
                c.aro.Color = med or GRIS
                c.bg.BackgroundTransparency = soyYo and 0.9 or 0.965
                c.borde.Transparency = soyYo and 0.45 or 1
                c.nombre.TextColor3 = soyYo and BLANCO or Color3.fromRGB(205, 205, 214)
                c.tu.Visible = soyYo
                -- en tu fila el nombre se acorta 38 px y la etiqueta YOU va al final de la columna del nombre
                c.nombre.Size = UDim2.new(0.5, soyYo and -110 or -72, 1, 0)
                c.tu.Position = UDim2.new(0.5, -36, 0.5, 0)
            else
                c.lugar.Text = ""
                c.pildora.BackgroundColor3 = Color3.fromRGB(60, 62, 78)
                c.nombre.Text = (f == 1) and "No results yet" or ""
                c.nombre.TextColor3 = GRIS
                c.dinero.Text, c.xp.Text, c.kd.Text = "", "", ""
                c.foto.Visible = false
                c.bg.BackgroundTransparency = 1
                c.borde.Transparency = 1
                c.tu.Visible = false
            end
        end
        -- las filas sin datos no se muestran (la pildora vacia se apaga)
        for f = 1, 5 do
            filas[f].pildora.Visible = (mostrarLista[f] ~= nil)
        end
        if P.ajustarAlto then P.ajustarAlto(#mostrarLista) end -- 20/12: el panel sigue a las filas
    end

    local function mostrar()
        P.gen = P.gen + 1
        local miGen = P.gen
        for _, g in ipairs(grupos) do
            for _, a in ipairs(g.items) do a.obj[a.prop] = 1 end
        end
        local base = panel:GetAttribute("EscalaBase") or 1
        panel.BackgroundTransparency = 1
        panel.Position = UDim2.new(0.5, 0, 0.5, 40)
        escala.Scale = base * 0.92
        borde.Transparency = 1
        panel.Visible = true
        TS:Create(panel, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 0.5, 8)}):Play()
        TS:Create(escala, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = base}):Play()
        TS:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
        TS:Create(borde, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 0.6}):Play()
        -- "SURVIVED" entra grande y se asienta
        resEscala.Scale = 1.35
        spawn(function()
            wait(0.18)
            if P.gen ~= miGen then return end
            TS:Create(resEscala, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
            -- La ronda limpia conserva sus datos sin confeti sobre la ventana.
        end)
        spawn(function()
            for _, g in ipairs(grupos) do
                wait(0.09)
                if P.gen ~= miGen then return end
                for _, a in ipairs(g.items) do
                    TS:Create(a.obj, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {[a.prop] = a.final}):Play()
                end
                -- tarjetas: entran con escala y rebote; filas: entran deslizando desde la derecha
                local obj = g.desliza
                if obj then
                    if g.destino then
                        obj.Position = g.destino + UDim2.new(0, 28, 0, 0)
                        TS:Create(obj, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = g.destino}):Play()
                    else
                        local esc = obj:FindFirstChildOfClass("UIScale")
                        if esc then
                            esc.Scale = 0.85
                            TS:Create(esc, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
                        end
                    end
                end
            end
        end)
    end

    local function ocultar()
        P.gen = P.gen + 1
        local miGen = P.gen
        local base = panel:GetAttribute("EscalaBase") or 1
        TS:Create(escala, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = base * 0.94}):Play()
        TS:Create(borde, TweenInfo.new(0.2), {Transparency = 1}):Play()
        local t = TS:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, 0, 0.5, 40), BackgroundTransparency = 1})
        t:Play()
        t.Completed:Connect(function()
            if P.gen == miGen then panel.Visible = false end
        end)
    end

    cerrar.Activated:Connect(ocultar)

    RN.resumenMostrar = function(ronda)
        titulo.Text = "ROUND " .. tostring(ronda) .. " COMPLETE"
        -- los numeros arrancan en 0 y suben cuando aparece cada tarjeta
        for k = 1, 3 do
            if numTween[k] then numTween[k]:Cancel() end
            numeros[k].Value = 0
            valores[k].Text = prefijos[k] .. "0"
        end
        mostrar()
        actualizar(true)
    end
    RN.resumenOcultar = function()
        if panel.Visible then ocultar() end
    end

    -- el servidor manda el resumen de cada jugador que cierra una ronda
    local remoto = game:GetService("ReplicatedStorage"):WaitForChild("RunNextResumen")
    if remoto then
        remoto.OnClientEvent:Connect(function(e)
            if type(e) == "table" then
                table.insert(RN.resumenes, e)
                if panel.Visible then actualizar(false) end
            end
        end)
    end
end
