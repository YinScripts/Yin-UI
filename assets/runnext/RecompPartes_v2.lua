-- RecompPartes (ModuleScript de RunNextMenu, carpeta Modulos; v243): franja, cabecera, chip de tiempo, boton X, tarjetas (con contar) y tabla de jugadores. Lo agrega a P.
-- Panel de recompensas de fin de ronda (v238), movido del cuerpo de RunNextMenu a modulos de max. 300 lineas (regla de v118) para dejar margen
-- bajo el tope de 200000 caracteres por script. Mismo codigo; solo cambia que lo compartido entre modulos va en la tabla P (P.gen, P.grupoActual).
return function(P)
    local AMBAR, BLANCO, GRIS, INDIGO, ROJO, TS, VERDE, abrirGrupo = P.AMBAR, P.BLANCO, P.GRIS, P.INDIGO, P.ROJO, P.TS, P.VERDE, P.abrirGrupo
    local borde, chispas, panel, redondo, registrar, texto = P.borde, P.chispas, P.panel, P.redondo, P.registrar, P.texto
    -- franja de color arriba (toma el color del resultado)
    abrirGrupo()
    -- 20/12 (Nick: mejorar la ventana): brillo suave arriba del panel
    local brilloArriba = Instance.new("Frame")
    brilloArriba.Name = "BrilloArriba"
    brilloArriba.BorderSizePixel = 0
    brilloArriba.Size = UDim2.new(1, 0, 0, 170)
    brilloArriba.BackgroundColor3 = BLANCO
    brilloArriba.BackgroundTransparency = 1
    brilloArriba.Parent = panel
    redondo(brilloArriba, UDim.new(0, 18))
    local brilloGrad = Instance.new("UIGradient", brilloArriba)
    brilloGrad.Rotation = 90
    brilloGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 1)})
    registrar(brilloArriba, "BackgroundTransparency")
    local franja = Instance.new("Frame")
    franja.Name = "Franja"
    franja.BorderSizePixel = 0
    franja.Position = UDim2.new(0, 24, 0, 31)
    franja.Size = UDim2.new(1, -48, 0, 1)
    franja.BackgroundColor3 = VERDE
    franja.BackgroundTransparency = 1
    franja.Parent = panel
    redondo(franja)
    local franjaGrad = Instance.new("UIGradient", franja)
    franjaGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 0.6)})
    registrar(franja, "BackgroundTransparency")
    -- cabecera: ronda, resultado grande con destello, detalle; a la derecha el chip de tiempo vivo y la X
    local marca = texto(panel, UDim2.new(0.5, -70, 0, 5), UDim2.new(0, 140, 0, 25), "RunNext", 20, BLANCO, Enum.Font.Garamond, Enum.TextXAlignment.Center)
    local titulo = texto(panel, UDim2.new(0, 20, 0, 38), UDim2.new(1, -40, 0, 15), "ROUND COMPLETE", 10, GRIS, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    local resultado = texto(panel, UDim2.new(0, 20, 0, 55), UDim2.new(1, -40, 0, 34), "RESULTS", 30, BLANCO, Enum.Font.Garamond, Enum.TextXAlignment.Center)
    local resEscala = Instance.new("UIScale", resultado)
    local brillo = Instance.new("UIGradient", resultado)
    brillo.Offset = Vector2.new(-1, 0)
    local function colorResultado(c)
        brillo.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c), ColorSequenceKeypoint.new(0.42, c), ColorSequenceKeypoint.new(0.5, BLANCO),
            ColorSequenceKeypoint.new(0.58, c), ColorSequenceKeypoint.new(1, c),
        })
        franja.BackgroundColor3 = BLANCO
        borde.Color = BLANCO
    end
    colorResultado(BLANCO)
    TS:Create(brillo, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1.4), {Offset = Vector2.new(1, 0)}):Play()
    local detalle = texto(panel, UDim2.new(0, 20, 0, 92), UDim2.new(1, -40, 0, 14), "", 11, GRIS, Enum.Font.GothamMedium, Enum.TextXAlignment.Center)

    local chipT = Instance.new("Frame")
    chipT.Name = "TiempoVivo"
    chipT.AnchorPoint = Vector2.new(0.5, 0)
    chipT.Position = UDim2.new(0.5, 0, 0, 112)
    chipT.Size = UDim2.new(0, 148, 0, 50)
    chipT.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    chipT.BackgroundTransparency = 1
    chipT.BorderSizePixel = 0
    chipT.Parent = panel
    redondo(chipT, UDim.new(0, 12))
    registrar(chipT, "BackgroundTransparency", 0.94)
    local chipBorde = Instance.new("UIStroke", chipT)
    chipBorde.Color = GRIS
    chipBorde.Thickness = 1
    chipBorde.Transparency = 1
    registrar(chipBorde, "Transparency", 0.55)
    local icoT = Instance.new("ImageLabel")
    icoT.BackgroundTransparency = 1
    icoT.Image = "rbxassetid://85473888890506"
    icoT.ImageColor3 = GRIS
    icoT.Position = UDim2.new(0, 10, 0, 9)
    icoT.Size = UDim2.new(0, 12, 0, 12)
    icoT.ImageTransparency = 1
    icoT.Parent = chipT
    registrar(icoT, "ImageTransparency")
    texto(chipT, UDim2.new(0, 26, 0, 8), UDim2.new(1, -34, 0, 14), "TIME ALIVE", 9, GRIS, Enum.Font.GothamBold)
    local tiempoVal = texto(chipT, UDim2.new(0, 10, 0, 22), UDim2.new(1, -20, 0, 26), "--:--", 22, BLANCO, Enum.Font.GothamBlack)

    local cerrar = Instance.new("TextButton")
    cerrar.Name = "Cerrar"
    cerrar.AnchorPoint = Vector2.new(1, 0)
    cerrar.Position = UDim2.new(1, -12, 0, 8)
    cerrar.Size = UDim2.new(0, 28, 0, 28)
    cerrar.BackgroundColor3 = Color3.fromRGB(38, 39, 42)
    cerrar.BackgroundTransparency = 1
    cerrar.BorderSizePixel = 0
    cerrar.AutoButtonColor = true
    cerrar.Text = "X"
    cerrar.TextColor3 = BLANCO
    cerrar.Font = Enum.Font.GothamBlack
    cerrar.TextSize = 14
    cerrar.TextTransparency = 1
    cerrar.Parent = panel
    redondo(cerrar) -- 20/12: boton X redondo con borde
    registrar(cerrar, "TextTransparency")
    registrar(cerrar, "BackgroundTransparency", 0.1)
    local cerrarBorde = Instance.new("UIStroke", cerrar)
    cerrarBorde.Color = GRIS
    cerrarBorde.Thickness = 1
    cerrarBorde.Transparency = 1
    cerrarBorde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    registrar(cerrarBorde, "Transparency", 0.5)
    -- tres tarjetas: dinero, XP y derribos de este jugador en la ronda (los numeros suben al aparecer)
    local valores = {}
    local numeros = {}
    local numTween = {}
    local escalasNum = {}
    local tarjetas = {}
    local prefijos = {"+", "+", ""}
    local fila = Instance.new("Frame")
    fila.Name = "Mis"
    fila.BackgroundTransparency = 1
    fila.Position = UDim2.new(0, 18, 0, 174)
    fila.Size = UDim2.new(1, -36, 0, 68)
    fila.Parent = panel
    local lista = Instance.new("UIListLayout", fila)
    lista.FillDirection = Enum.FillDirection.Horizontal
    lista.Padding = UDim.new(0, 8)
    lista.SortOrder = Enum.SortOrder.LayoutOrder
    -- {titulo, color, icono (o nil), texto de la insignia si no hay icono}
    local TARJETAS = {
        {"STELLARS", AMBAR, "rbxassetid://138523805212117"},
        {"XP", INDIGO, "rbxassetid://136141469398409"},
        {"KNOCKDOWNS", ROJO, nil, "KO"},
    }
    for k = 1, 3 do
        abrirGrupo()
        local def = TARJETAS[k]
        local card = Instance.new("Frame")
        card.Name = def[1]
        card.LayoutOrder = k
        card.Size = UDim2.new(1 / 3, -6, 1, 0)
        card.BackgroundColor3 = Color3.fromRGB(38, 39, 42)
        card.BackgroundTransparency = 1
        card.BorderSizePixel = 0
        card.Parent = fila
        P.grupoActual.desliza = card -- las tarjetas estan en un UIListLayout: entran con escala (no se puede mover su Position)
        Instance.new("UIScale", card)
        redondo(card, UDim.new(0, 14))
        local g = Instance.new("UIGradient", card)
        g.Rotation = 90
        g.Color = ColorSequence.new(Color3.fromRGB(48, 49, 52), Color3.fromRGB(23, 24, 27))
        g.Transparency = NumberSequence.new(0.08, 0.2)
        registrar(card, "BackgroundTransparency")
        local st = Instance.new("UIStroke", card)
        st.Color = GRIS
        st.Thickness = 1
        st.Transparency = 1
        registrar(st, "Transparency", 0.45) -- 20/12: borde de tarjeta un poco mas marcado
        -- 20/12: linea de luz arriba de cada tarjeta
        local luz = Instance.new("Frame")
        luz.Name = "Luz"
        luz.BorderSizePixel = 0
        luz.AnchorPoint = Vector2.new(0.5, 0)
        luz.Position = UDim2.new(0.5, 0, 0, 0)
        luz.Size = UDim2.new(0.6, 0, 0, 1)
        luz.BackgroundColor3 = BLANCO
        luz.BackgroundTransparency = 1
        luz.Parent = card
        local luzGrad = Instance.new("UIGradient", luz)
        luzGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.3), NumberSequenceKeypoint.new(1, 1)})
        registrar(luz, "BackgroundTransparency")
        -- insignia redonda con icono
        local ins = Instance.new("Frame")
        ins.Position = UDim2.new(0, 10, 0, 10)
        ins.Size = UDim2.new(0, 22, 0, 22)
        ins.BackgroundColor3 = def[2]
        ins.BackgroundTransparency = 1
        ins.BorderSizePixel = 0
        ins.Parent = card
        redondo(ins)
        registrar(ins, "BackgroundTransparency", 0.75)
        if def[3] then
            local im = Instance.new("ImageLabel")
            im.BackgroundTransparency = 1
            im.Image = def[3]
            im.ImageColor3 = (k == 1) and BLANCO or def[2]
            im.AnchorPoint = Vector2.new(0.5, 0.5)
            im.Position = UDim2.new(0.5, 0, 0.5, 0)
            im.Size = UDim2.new(0, 14, 0, 14)
            im.ImageTransparency = 1
            im.Parent = ins
            registrar(im, "ImageTransparency")
        else
            texto(ins, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), def[4], 9, def[2], Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
        end
        local rotulo = texto(card, UDim2.new(0, 35, 0, 14), UDim2.new(1, -38, 0, 14), def[1], 9, BLANCO, Enum.Font.GothamBold)
        rotulo.TextScaled = true
        local limite = Instance.new("UITextSizeConstraint", rotulo)
        limite.MaxTextSize = 9
        local v = texto(card, UDim2.new(0, 6, 0, 34), UDim2.new(1, -12, 0, 28), prefijos[k] .. "0", 24, BLANCO, Enum.Font.Garamond, Enum.TextXAlignment.Center)
        local ve = Instance.new("UIScale", v)
        valores[k] = v
        escalasNum[k] = ve
        tarjetas[k] = card
        local nv = Instance.new("NumberValue")
        nv.Name = "Num" .. k
        nv.Parent = panel
        nv.Changed:Connect(function(x) valores[k].Text = prefijos[k] .. tostring(math.floor(x + 0.5)) end)
        numeros[k] = nv
    end
    P.gen = 0 -- v243: compartido entre RecompPartes (contar) y RecompLogica (mostrar/ocultar)
    local function contar(k, objetivo, conRetardo)
        if numTween[k] then numTween[k]:Cancel() end
        local retardo = conRetardo and (0.35 + 0.16 * k) or 0
        local tw = TS:Create(numeros[k], TweenInfo.new(0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, retardo), {Value = objetivo})
        numTween[k] = tw
        local miGen = P.gen
        tw.Completed:Connect(function(estado)
            if estado ~= Enum.PlaybackState.Completed or P.gen ~= miGen or not panel.Visible then return end
            -- al terminar de subir: el numero da un salto y, si hay recompensa, chispas del color de la tarjeta
            escalasNum[k].Scale = 1.22
            TS:Create(escalasNum[k], TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
            -- Sin chispas para mantener el estilo limpio.
        end)
        tw:Play()
    end
    -- tabla de jugadores: encabezado y hasta 5 filas (lugar, foto, nombre, dinero, XP, derribos). Tu fila va resaltada.
    local tabla = Instance.new("Frame")
    tabla.Name = "Tabla"
    tabla.BackgroundTransparency = 1
    tabla.Position = UDim2.new(0, 18, 0, 246)
    tabla.Size = UDim2.new(1, -36, 0, 152)
    tabla.Parent = panel
    local filas = {}
    for f = 0, 5 do
        abrirGrupo()
        local enc = (f == 0)
        local fondo = Instance.new("Frame")
        fondo.Name = enc and "Encabezado" or ("Fila" .. f)
        fondo.BackgroundColor3 = BLANCO
        fondo.BackgroundTransparency = 1
        fondo.BorderSizePixel = 0
        fondo.Position = UDim2.new(0, 0, 0, enc and 0 or (20 + (f - 1) * 26))
        fondo.Size = UDim2.new(1, 0, 0, enc and 16 or 24)
        fondo.Parent = tabla
        if not enc then
            P.grupoActual.desliza = fondo
            P.grupoActual.destino = fondo.Position
        end
        redondo(fondo, UDim.new(0, 8))
        local tz = enc and 9 or 12
        local colorT = enc and GRIS or BLANCO
        local fuente = enc and Enum.Font.GothamBold or Enum.Font.GothamMedium
        local c = {bg = fondo}
        if enc then
            c.lugar = texto(fondo, UDim2.new(0, 6, 0, 0), UDim2.new(0, 34, 1, 0), "", tz, GRIS, Enum.Font.GothamBold)
        else
            -- pildora del lugar (oro / plata / bronce para el 1, 2 y 3)
            local pil = Instance.new("Frame")
            pil.Name = "Lugar"
            pil.AnchorPoint = Vector2.new(0, 0.5)
            pil.Position = UDim2.new(0, 4, 0.5, 0)
            pil.Size = UDim2.new(0, 34, 0, 18)
            pil.BackgroundColor3 = Color3.fromRGB(60, 62, 78)
            pil.BackgroundTransparency = 1
            pil.BorderSizePixel = 0
            pil.Parent = fondo
            redondo(pil)
            registrar(pil, "BackgroundTransparency", 0.15)
            c.pildora = pil
            c.lugar = texto(pil, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), "", 10, BLANCO, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
            local av = Instance.new("ImageLabel")
            av.Name = "Foto"
            av.AnchorPoint = Vector2.new(0, 0.5)
            av.BackgroundColor3 = Color3.fromRGB(40, 43, 58)
            av.BorderSizePixel = 0
            av.Position = UDim2.new(0, 46, 0.5, 0)
            av.Size = UDim2.new(0, 20, 0, 20)
            av.Image = ""
            av.Visible = false
            av.Parent = fondo
            redondo(av)
            registrar(av, "ImageTransparency")
            local aro = Instance.new("UIStroke", av)
            aro.Thickness = 1.5
            aro.Color = GRIS
            c.foto = av
            c.aro = aro
            -- etiqueta YOU (solo en tu fila)
            local tu = Instance.new("TextLabel")
            tu.Name = "Tu"
            tu.AnchorPoint = Vector2.new(0, 0.5)
            tu.Size = UDim2.new(0, 30, 0, 14)
            tu.BackgroundColor3 = VERDE
            tu.BackgroundTransparency = 0.15
            tu.BorderSizePixel = 0
            tu.Text = "YOU"
            tu.TextSize = 8
            tu.Font = Enum.Font.GothamBlack
            tu.TextColor3 = Color3.fromRGB(16, 20, 18)
            tu.Visible = false
            tu.Parent = fondo
            redondo(tu)
            c.tu = tu
            local miBorde = Instance.new("UIStroke", fondo)
            miBorde.Color = VERDE
            miBorde.Thickness = 1
            miBorde.Transparency = 1
            c.borde = miBorde
        end
        c.nombre = texto(fondo, UDim2.new(0, enc and 46 or 72, 0, 0), UDim2.new(0.5, enc and -46 or -72, 1, 0), "", tz, colorT, fuente)
        c.dinero = texto(fondo, UDim2.new(0.50, 0, 0, 0), UDim2.new(0.18, -4, 1, 0), "", tz, enc and GRIS or AMBAR, enc and fuente or Enum.Font.GothamBold, Enum.TextXAlignment.Right)
        c.xp = texto(fondo, UDim2.new(0.68, 0, 0, 0), UDim2.new(0.15, -4, 1, 0), "", tz, enc and GRIS or INDIGO, enc and fuente or Enum.Font.GothamBold, Enum.TextXAlignment.Right)
        c.kd = texto(fondo, UDim2.new(0.83, 0, 0, 0), UDim2.new(0.17, -8, 1, 0), "", tz, enc and GRIS or ROJO, enc and fuente or Enum.Font.GothamBold, Enum.TextXAlignment.Right)
        filas[f] = c
    end
    filas[0].lugar.Text = "#"
    filas[0].nombre.Text = "PLAYER"
    filas[0].dinero.Text = "STELLARS"
    filas[0].xp.Text = "XP"
    filas[0].kd.Text = "DOWNS"
    -- v243: lo que usa RecompLogica
    P.cerrar = cerrar
    P.colorResultado = colorResultado
    P.contar = contar
    P.detalle = detalle
    P.filas = filas
    P.numTween = numTween
    P.numeros = numeros
    P.prefijos = prefijos
    P.resEscala = resEscala
    P.resultado = resultado
    P.tiempoVal = tiempoVal
    P.titulo = titulo
    P.valores = valores
end
