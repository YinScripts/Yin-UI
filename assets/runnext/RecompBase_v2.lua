-- RecompBase (ModuleScript de RunNextMenu, carpeta Modulos; v243): panel, escala, aparicion por grupos, colores y ayudantes (texto, chispas, confeti). Devuelve la tabla P.
-- Panel de recompensas de fin de ronda (v238), movido del cuerpo de RunNextMenu a modulos de max. 300 lineas (regla de v118) para dejar margen
-- bajo el tope de 200000 caracteres por script. Mismo codigo; solo cambia que lo compartido entre modulos va en la tabla P (P.gen, P.grupoActual).
return function(rnGui, RN, LP)
    local P = {}
    local TS = game:GetService("TweenService")
    local Debris = game:GetService("Debris")
    RN.resumenes = {}
    local ALTO_PANEL = 410 -- 20/12 (Nick: mejorar la ventana): el alto ahora sigue a las filas de jugadores (P.ajustarAlto)
    local panel = Instance.new("Frame")
    panel.Name = "RoundSummary"
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.new(0.5, 0, 0.5, 8)
    panel.Size = UDim2.new(0.88, 0, 0, ALTO_PANEL)
    panel.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
    panel.BackgroundTransparency = 1
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.Parent = rnGui
    local tam = Instance.new("UISizeConstraint", panel)
    tam.MaxSize = Vector2.new(360, ALTO_PANEL)
    tam.MinSize = Vector2.new(280, ALTO_PANEL)
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)
    local fondoGrad = Instance.new("UIGradient", panel)
    fondoGrad.Rotation = 90
    fondoGrad.Color = ColorSequence.new(Color3.fromRGB(31, 32, 35), Color3.fromRGB(13, 14, 16))
    local borde = Instance.new("UIStroke", panel)
    borde.Color = Color3.fromRGB(255, 255, 255)
    borde.Transparency = 1
    borde.Thickness = 1
    local escala = Instance.new("UIScale", panel)
    -- si la pantalla es baja, el panel se achica para no tapar el temporizador de arriba
    local function ajustarEscala()
        local alto = rnGui.AbsoluteSize.Y
        local k = 1
        if alto > 0 then k = math.min(1, math.max(0.1, (alto - 120) / ALTO_PANEL)) end -- 20/12: deja libre el temporizador de arriba
        panel:SetAttribute("EscalaBase", math.max(0.1, k))
    end
    ajustarEscala()
    rnGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        ajustarEscala()
        if panel.Visible then escala.Scale = panel:GetAttribute("EscalaBase") or 1 end
    end)

    -- Cada grupo aparece de una vez, en orden. Los elementos empiezan transparentes y van a su transparencia final.
    local grupos = {}
    local grupoActual = nil
    local function abrirGrupo()
        grupoActual = {items = {}} -- .desliza (objeto que entra deslizando) y .destino (su posicion final) se ponen al crear la tarjeta o la fila
        P.grupoActual = grupoActual -- v243: RecompPartes lo usa (tarjetas y filas)
        table.insert(grupos, grupoActual)
    end
    local function registrar(obj, prop, final)
        table.insert(grupoActual.items, {obj = obj, prop = prop, final = final or 0})
    end

    local BLANCO = Color3.fromRGB(255, 255, 255)
    local GRIS = Color3.fromRGB(150, 152, 168)
    local VERDE = Color3.fromRGB(230, 230, 230)
    local AMBAR = Color3.fromRGB(225, 210, 175)
    local INDIGO = Color3.fromRGB(225, 225, 228)
    local ROJO = Color3.fromRGB(205, 205, 210)
    local MEDALLAS = {Color3.fromRGB(220, 198, 150), Color3.fromRGB(205, 210, 215), Color3.fromRGB(186, 157, 137)}
    local function texto(padre, pos, siz, txt, tam_, color, fuente, alin, final)
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Position = pos
        t.Size = siz
        t.Text = txt
        t.TextSize = tam_
        t.TextColor3 = color
        t.Font = fuente
        t.TextXAlignment = alin or Enum.TextXAlignment.Left
        t.TextTruncate = Enum.TextTruncate.AtEnd
        t.Parent = padre
        registrar(t, "TextTransparency", final)
        return t
    end
    local function formatoTiempo(seg)
        local s = math.max(0, math.floor(seg or 0))
        return string.sub(string.format("%02d:%02d", math.floor(s / 60), s % 60), 2)
    end
    local function lugar(n)
        if n == 1 then return "1st" elseif n == 2 then return "2nd" elseif n == 3 then return "3rd" end
        return tostring(n) .. "th"
    end
    local function redondo(obj, r)
        Instance.new("UICorner", obj).CornerRadius = r or UDim.new(1, 0)
    end
    -- chispas que salen disparadas desde el centro de un objeto (solo visual, se borran solas)
    local function chispas(padre, color, cuantas)
        for _ = 1, cuantas do
            local c = Instance.new("Frame")
            c.AnchorPoint = Vector2.new(0.5, 0.5)
            c.Position = UDim2.new(0.5, 0, 0.5, 0)
            local lado = math.random(3, 6)
            c.Size = UDim2.new(0, lado, 0, lado)
            c.Rotation = 45
            c.BackgroundColor3 = (math.random() < 0.35) and BLANCO or color
            c.BorderSizePixel = 0
            c.ZIndex = 20
            c.Parent = padre
            local ang = math.random() * math.pi * 2
            local dist = math.random(26, 52)
            local dur = 0.45 + math.random() * 0.3
            TS:Create(c, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(0.5, math.cos(ang) * dist, 0.5, math.sin(ang) * dist * 0.6),
                BackgroundTransparency = 1, Rotation = 45 + math.random(-180, 180),
            }):Play()
            Debris:AddItem(c, dur + 0.1)
        end
    end
    -- confeti que cae desde arriba del panel (ronda limpia)
    local function confeti()
        local paleta = {VERDE, BLANCO, AMBAR, INDIGO}
        for _ = 1, 22 do
            local f = Instance.new("Frame")
            f.Size = UDim2.new(0, math.random(4, 7), 0, math.random(7, 11))
            f.BackgroundColor3 = paleta[math.random(1, #paleta)]
            f.BorderSizePixel = 0
            f.Rotation = math.random(0, 360)
            f.ZIndex = 25
            local x0 = math.random()
            f.Position = UDim2.new(x0, 0, 0, -10)
            f.Parent = panel
            local dur = 1.2 + math.random()
            TS:Create(f, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = UDim2.new(x0 + (math.random() - 0.5) * 0.15, 0, 0.75, 0),
                Rotation = f.Rotation + math.random(-360, 360), BackgroundTransparency = 1,
            }):Play()
            Debris:AddItem(f, dur + 0.1)
        end
    end

    -- 20/12: el panel se ajusta a la cantidad de filas (antes quedaba un hueco negro grande con 1 jugador)
    function P.ajustarAlto(filasVisibles)
        local n = math.clamp(filasVisibles or 1, 1, 5)
        ALTO_PANEL = 282 + 26 * n
        panel.Size = UDim2.new(0.88, 0, 0, ALTO_PANEL)
        tam.MaxSize = Vector2.new(360, ALTO_PANEL)
        tam.MinSize = Vector2.new(280, ALTO_PANEL)
        ajustarEscala()
        if panel.Visible then escala.Scale = panel:GetAttribute("EscalaBase") or 1 end
    end
    -- borde con brillo arriba que se apaga hacia abajo
    local bordeGrad = Instance.new("UIGradient", borde)
    bordeGrad.Rotation = 90
    bordeGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0.55), NumberSequenceKeypoint.new(1, 0.85)})

    -- v243: lo que usan RecompPartes y RecompLogica
    P.RN, P.LP = RN, LP
    P.AMBAR = AMBAR
    P.BLANCO = BLANCO
    P.GRIS = GRIS
    P.INDIGO = INDIGO
    P.MEDALLAS = MEDALLAS
    P.ROJO = ROJO
    P.TS = TS
    P.VERDE = VERDE
    P.abrirGrupo = abrirGrupo
    P.borde = borde
    P.chispas = chispas
    P.confeti = confeti
    P.escala = escala
    P.formatoTiempo = formatoTiempo
    P.grupos = grupos
    P.lugar = lugar
    P.panel = panel
    P.redondo = redondo
    P.registrar = registrar
    P.texto = texto
    return P
end
