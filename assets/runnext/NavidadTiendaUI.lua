-- Interfaz de la tienda de Navidad. Se conecta al botón del menú cuando el evento esté listo.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local M={}
local gui,scene,estado,pagina,seleccion
local premiosPorPagina=9
-- 19/12: iconos propios (una hoja de 5x4 celdas de 200 px, imagen 79862441698002; navtienda/iconos.py)
local ICONOS="rbxassetid://79862441698002"
local ORDEN_ICONOS={gorro_navideno=0,bola_nieve=1,bufanda_roja=2,rastro_nieve=3,orejas_reno=4,baile_muneco=5,aura_copos=6,cuernos_luces=7,regalo_sorpresa=8,
 rastro_luces=9,halo_estrella=10,aurora_boreal=11,moto_dulce=12,ciervo_navidad=13,trineo_navidad=14,guadana_dulce=15,dragon_hielo=16}
local ocultas={}
local colores={basico=Color3.fromRGB(155,155,155),raro=Color3.fromRGB(75,150,255),epico=Color3.fromRGB(185,95,240),legendario=Color3.fromRGB(250,201,65)}
local function crear(clase,prop,padre)
 local o=Instance.new(clase); for k,v in pairs(prop) do o[k]=v end; o.Parent=padre; return o
end
local function borde(obj,c) crear("UIStroke",{Color=c,Thickness=1.5,Transparency=.15},obj) end
local function redondear(obj) crear("UICorner",{CornerRadius=UDim.new(0,8)},obj) end
-- 20/12 (Nick: mejorar diseño del cartel de canje, EXIT y Reclamar): ayudas de estilo
local TS=game:GetService("TweenService")
local NOMBRE_RAREZA={basico="BÁSICO",raro="RARO",epico="ÉPICO",legendario="LEGENDARIO"}
local function esquina(obj,px) crear("UICorner",{CornerRadius=px and UDim.new(0,px) or UDim.new(1,0)},obj) end
local function degradado(obj,c1,c2,rot) return crear("UIGradient",{Color=ColorSequence.new(c1,c2),Rotation=rot or 90},obj) end
local function contorno(obj,c,grosor,transp) return crear("UIStroke",{Color=c,Thickness=grosor or 2,Transparency=transp or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},obj) end
local function presionar(btn)
 local esc=crear("UIScale",{Scale=1},btn)
 btn.MouseButton1Down:Connect(function() TS:Create(esc,TweenInfo.new(.08),{Scale=.93}):Play() end)
 local function soltar() TS:Create(esc,TweenInfo.new(.18,Enum.EasingStyle.Back),{Scale=1}):Play() end
 btn.MouseButton1Up:Connect(soltar); btn.MouseLeave:Connect(soltar)
 return esc
end
function M.cerrar()
 if scene then scene.cerrar() end
 if gui then gui:Destroy() end
 gui=nil; scene=nil; seleccion=nil
 -- 19/12: vuelve a mostrar el menu que se oculto al abrir la tienda
 for g in pairs(ocultas) do if g.Parent then g.Enabled=true end end
 ocultas={}
end
function M.abrir()
 M.cerrar()
 local p=Players.LocalPlayer; local remote=RS:FindFirstChild("RunNextNavidadTienda")
 if not p or not remote then return false,"Tienda no disponible" end
 local ok,resultado,datos=pcall(function() return remote:InvokeServer("datos") end)
 if not ok or not resultado or type(datos)~="table" then return false,"No se pudieron cargar los premios" end
 estado=datos; pagina=1; seleccion=nil
 local escena=require(script.Parent:WaitForChild("NavidadEscena"))
 local e,err=escena.abrir()
 if not e then return false,err end
 scene=escena
 gui=crear("ScreenGui",{Name="RunNextNavidadTiendaUI",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=2200,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},p:WaitForChild("PlayerGui"))
 -- 19/12 (Nick: el menu se veia encima de la tienda): mientras la tienda esta abierta se ocultan las otras pantallas del juego
 for _,g in ipairs(p.PlayerGui:GetChildren()) do
  if g:IsA("ScreenGui") and g~=gui and g.Enabled and g.Name~="StudioPlusSalida" then ocultas[g]=true; g.Enabled=false end
 end
 local header=crear("TextLabel",{Name="Titulo",Position=UDim2.fromScale(.3,.648),Size=UDim2.fromScale(.4,.058),BackgroundTransparency=1,Text="Evento de Navidad",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(255,255,255),TextStrokeTransparency=.65},gui)
 local saldo=crear("TextLabel",{Name="Copos",Position=UDim2.fromScale(.02,.40),Size=UDim2.fromScale(.15,.07),BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextStrokeTransparency=.5,Text="❄ "..tostring(estado.copos),TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(223,248,255)},gui); redondear(saldo)
 local mision=crear("TextButton",{Name="MisionDiaria",Position=UDim2.fromScale(.795,.04),Size=UDim2.fromScale(.185,.105),BackgroundColor3=Color3.new(1,1,1),Text="",AutoButtonColor=false},gui); esquina(mision,14)
 local misionGrad=degradado(mision,Color3.fromRGB(70,200,130),Color3.fromRGB(24,120,78))
 local misionBorde=contorno(mision,Color3.fromRGB(190,255,215),2,.35)
 crear("TextLabel",{Name="Etiqueta",Position=UDim2.fromScale(.07,.08),Size=UDim2.fromScale(.86,.27),BackgroundTransparency=1,Text="MISIÓN DIARIA",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(225,255,235),TextTransparency=.15},mision)
 local misionTexto=crear("TextLabel",{Name="Texto",Position=UDim2.fromScale(.07,.36),Size=UDim2.fromScale(.86,.56),BackgroundTransparency=1,Text="",TextScaled=true,TextWrapped=true,Font=Enum.Font.GothamBlack,TextColor3=Color3.new(1,1,1),TextStrokeTransparency=.7},mision)
 presionar(mision)
 local brillo -- pulso cuando se puede reclamar
 local function textoMision()
  local m=estado.mision
  if brillo then brillo:Cancel(); brillo=nil; misionBorde.Transparency=.35 end
  if not m then misionTexto.Text="Sobrevive una ronda"; return end
  if m.cobrada then
   misionTexto.Text="¡Reclamada! ✓"
   misionGrad.Color=ColorSequence.new(Color3.fromRGB(78,84,96),Color3.fromRGB(46,50,60)); misionBorde.Color=Color3.fromRGB(150,156,170)
  elseif m.completa then
   misionTexto.Text="Reclamar ❄ 40"
   misionGrad.Color=ColorSequence.new(Color3.fromRGB(80,225,145),Color3.fromRGB(24,130,82)); misionBorde.Color=Color3.fromRGB(200,255,220)
   brillo=TS:Create(misionBorde,TweenInfo.new(.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=0}); brillo:Play()
  else
   misionTexto.Text="Sobrevive una ronda · ❄ 40"
   misionGrad.Color=ColorSequence.new(Color3.fromRGB(40,92,74),Color3.fromRGB(20,52,44)); misionBorde.Color=Color3.fromRGB(120,200,160)
  end
 end
 textoMision()
 local exit=crear("TextButton",{Name="Exit",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.957),Size=UDim2.fromScale(.15,.062),BackgroundColor3=Color3.new(1,1,1),Text="",AutoButtonColor=false},gui); esquina(exit)
 degradado(exit,Color3.fromRGB(240,78,86),Color3.fromRGB(150,22,38)); contorno(exit,Color3.fromRGB(255,190,195),2,.3)
 crear("TextLabel",{Name="Texto",Position=UDim2.fromScale(.1,.14),Size=UDim2.fromScale(.8,.72),BackgroundTransparency=1,Text="✕  EXIT",TextScaled=true,Font=Enum.Font.GothamBlack,TextColor3=Color3.new(1,1,1),TextStrokeTransparency=.75},exit)
 presionar(exit)
 local strip=crear("Frame",{Name="Premios",Position=UDim2.fromScale(.03,.715),Size=UDim2.fromScale(.94,.2),BackgroundColor3=Color3.fromRGB(12,14,20),BackgroundTransparency=.55},gui); redondear(strip)
 local titulo=crear("TextLabel",{Name="Rango",Position=UDim2.fromScale(.4,.612),Size=UDim2.fromScale(.2,.034),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.GothamMedium,TextColor3=Color3.fromRGB(205,208,218)},gui)
 local back=crear("TextButton",{Name="Anterior",Position=UDim2.fromScale(.005,.12),Size=UDim2.fromScale(.055,.78),BackgroundColor3=Color3.fromRGB(60,69,76),Text="<",TextScaled=true,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold},strip); redondear(back)
 local nextb=crear("TextButton",{Name="Siguiente",Position=UDim2.fromScale(.94,.12),Size=UDim2.fromScale(.055,.78),BackgroundColor3=Color3.fromRGB(60,69,76),Text=">",TextScaled=true,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold},strip); redondear(nextb)
 local contenido=crear("Frame",{Name="Tarjetas",Position=UDim2.fromScale(.065,.06),Size=UDim2.fromScale(.87,.9),BackgroundTransparency=1},strip)
 crear("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(.006,0)},contenido)
 -- 20/12 (Nick: mejorar el cartel de canje): fondo oscurecido + tarjeta con icono, rareza, precio y botones con degradado
 local velo=crear("TextButton",{Name="VeloConfirmar",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.45,Text="",AutoButtonColor=false,Visible=false,ZIndex=5},gui)
 local dialogo=crear("Frame",{Name="Confirmar",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.44),Size=UDim2.fromScale(.42,.42),BackgroundColor3=Color3.new(1,1,1),Visible=false,ZIndex=6},gui); esquina(dialogo,18)
 degradado(dialogo,Color3.fromRGB(34,37,48),Color3.fromRGB(16,18,24))
 local dialogoBorde=contorno(dialogo,Color3.fromRGB(220,212,191),2,.2)
 local dialogoEsc=crear("UIScale",{Scale=1},dialogo)
 crear("UIAspectRatioConstraint",{AspectRatio=1.9},dialogo)
 local franja=crear("Frame",{Name="Franja",Position=UDim2.fromScale(.06,0),Size=UDim2.fromScale(.88,.025),BackgroundColor3=Color3.fromRGB(220,212,191),BorderSizePixel=0,ZIndex=7},dialogo); esquina(franja)
 local marco=crear("Frame",{Name="Marco",Position=UDim2.fromScale(.045,.1),Size=UDim2.fromScale(.27,.51),BackgroundColor3=Color3.fromRGB(40,44,58),ZIndex=7},dialogo); esquina(marco,14)
 local marcoBorde=contorno(marco,Color3.fromRGB(155,155,155),2,.1)
 local marcoGrad=degradado(marco,Color3.fromRGB(60,66,84),Color3.fromRGB(28,31,40),45)
 local icono=crear("ImageLabel",{Position=UDim2.fromScale(.1,.1),Size=UDim2.fromScale(.8,.8),BackgroundTransparency=1,Image=ICONOS,ImageRectSize=Vector2.new(200,200),ScaleType=Enum.ScaleType.Fit,ZIndex=8},marco)
 local nombre=crear("TextLabel",{Position=UDim2.fromScale(.35,.1),Size=UDim2.fromScale(.6,.17),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.GothamBlack,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7},dialogo)
 local pildora=crear("Frame",{Name="Rareza",Position=UDim2.fromScale(.35,.3),Size=UDim2.fromScale(.24,.1),BackgroundColor3=Color3.fromRGB(155,155,155),BackgroundTransparency=.75,ZIndex=7},dialogo); esquina(pildora)
 local pildoraBorde=contorno(pildora,Color3.fromRGB(155,155,155),1.5,0)
 local rareza=crear("TextLabel",{Position=UDim2.fromScale(.08,.12),Size=UDim2.fromScale(.84,.76),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1),ZIndex=8},pildora)
 crear("TextLabel",{Position=UDim2.fromScale(.35,.43),Size=UDim2.fromScale(.6,.08),BackgroundTransparency=1,Text="Creador: RunNext",TextScaled=true,Font=Enum.Font.Gotham,TextColor3=Color3.fromRGB(165,170,185),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7},dialogo)
 local mensaje=crear("TextLabel",{Position=UDim2.fromScale(.35,.52),Size=UDim2.fromScale(.6,.1),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(255,218,160),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7},dialogo)
 crear("Frame",{Name="Linea",Position=UDim2.fromScale(.045,.68),Size=UDim2.fromScale(.91,.006),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=.88,BorderSizePixel=0,ZIndex=7},dialogo)
 local volver=crear("TextButton",{Name="Back",Position=UDim2.fromScale(.045,.75),Size=UDim2.fromScale(.42,.18),BackgroundColor3=Color3.fromRGB(46,50,62),Text="",AutoButtonColor=false,ZIndex=7},dialogo); esquina(volver,12)
 contorno(volver,Color3.fromRGB(150,156,175),2,.45); presionar(volver)
 crear("TextLabel",{Position=UDim2.fromScale(.1,.18),Size=UDim2.fromScale(.8,.64),BackgroundTransparency=1,Text="BACK",TextScaled=true,Font=Enum.Font.GothamBlack,TextColor3=Color3.fromRGB(225,228,238),ZIndex=8},volver)
 local canjear=crear("TextButton",{Name="Redeem",Position=UDim2.fromScale(.535,.75),Size=UDim2.fromScale(.42,.18),BackgroundColor3=Color3.new(1,1,1),Text="",AutoButtonColor=false,ZIndex=7},dialogo); esquina(canjear,12)
 local canjearGrad=degradado(canjear,Color3.fromRGB(80,225,145),Color3.fromRGB(24,130,82))
 local canjearBorde=contorno(canjear,Color3.fromRGB(200,255,220),2,.3); presionar(canjear)
 local canjearTexto=crear("TextLabel",{Position=UDim2.fromScale(.08,.18),Size=UDim2.fromScale(.84,.64),BackgroundTransparency=1,Text="REDEEM",TextScaled=true,Font=Enum.Font.GothamBlack,TextColor3=Color3.new(1,1,1),TextStrokeTransparency=.75,ZIndex=8},canjear)
 local function cerrarDialogo() dialogo.Visible=false; velo.Visible=false end
 local function abrirDialogo(d)
  local c=colores[d.rareza] or Color3.fromRGB(155,155,155)
  nombre.Text=d.nombre
  rareza.Text=NOMBRE_RAREZA[d.rareza] or "PREMIO"
  pildora.BackgroundColor3=c; pildoraBorde.Color=c; marcoBorde.Color=c; franja.BackgroundColor3=c; dialogoBorde.Color=c
  local idx=ORDEN_ICONOS[d.id]
  icono.Visible=idx~=nil
  if idx then icono.ImageRectOffset=Vector2.new((idx%5)*200,math.floor(idx/5)*200) end
  if d.poseido then
   mensaje.Text="Ya tienes este premio"; mensaje.TextColor3=Color3.fromRGB(150,230,170)
   canjearTexto.Text="TUYO ✓"; canjearGrad.Color=ColorSequence.new(Color3.fromRGB(78,84,96),Color3.fromRGB(46,50,60)); canjearBorde.Color=Color3.fromRGB(150,156,170)
  elseif d.disponible then
   local alcanza=(tonumber(estado.copos) or 0)>=(tonumber(d.precio) or 0)
   mensaje.Text=alcanza and ("Precio: ❄ "..tostring(d.precio)) or ("Te faltan ❄ "..tostring((tonumber(d.precio) or 0)-(tonumber(estado.copos) or 0)))
   mensaje.TextColor3=alcanza and Color3.fromRGB(223,248,255) or Color3.fromRGB(255,150,150)
   canjearTexto.Text="REDEEM  ❄ "..tostring(d.precio)
   canjearGrad.Color=ColorSequence.new(Color3.fromRGB(80,225,145),Color3.fromRGB(24,130,82)); canjearBorde.Color=Color3.fromRGB(200,255,220)
  else
   mensaje.Text="Todavía no disponible"; mensaje.TextColor3=Color3.fromRGB(255,218,160)
   canjearTexto.Text="PRONTO"; canjearGrad.Color=ColorSequence.new(Color3.fromRGB(78,84,96),Color3.fromRGB(46,50,60)); canjearBorde.Color=Color3.fromRGB(150,156,170)
  end
  velo.Visible=true; dialogo.Visible=true
  dialogoEsc.Scale=.85; TS:Create(dialogoEsc,TweenInfo.new(.22,Enum.EasingStyle.Back),{Scale=1}):Play()
 end
 velo.Activated:Connect(cerrarDialogo)
 local estadoVista=crear("TextLabel",{Name="Vista",Position=UDim2.fromScale(.3,.07),Size=UDim2.fromScale(.4,.055),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.Gotham,TextColor3=Color3.fromRGB(240,235,218),TextStrokeTransparency=.4},gui)
 local function actualizar()
  local good,si,v=pcall(function() return remote:InvokeServer("datos") end)
  if good and si and type(v)=="table" then estado=v; saldo.Text="❄ "..tostring(v.copos); textoMision() end
 end
 local function vista(def)
  if def.tipo=="cosmetico" or def.tipo=="emote" then pcall(function() remote:InvokeServer("previsualizar",def.id) end) end
  local ok,razon=scene.mostrar(def)
  estadoVista.Text=ok and def.nombre or (razon or "Vista previa no disponible")
 end
 local function dibujar()
  for _,v in ipairs(contenido:GetChildren()) do if v:IsA("GuiObject") then v:Destroy() end end
  local first=(pagina-1)*premiosPorPagina+1; local last=math.min(#estado.catalogo,first+premiosPorPagina-1)
  titulo.Text="("..first.."–"..last..")"
  for i=first,last do
   local d=estado.catalogo[i]
   local card=crear("TextButton",{Name=d.id,LayoutOrder=i,Size=UDim2.fromScale(.105,1),BackgroundColor3=Color3.fromRGB(22,26,34),BackgroundTransparency=.35,Text="",AutoButtonColor=true},contenido); redondear(card); borde(card,colores[d.rareza] or Color3.fromRGB(155,155,155))
   local idx=ORDEN_ICONOS[d.id]
   if idx then crear("ImageLabel",{Position=UDim2.fromScale(.17,.06),Size=UDim2.fromScale(.66,.44),BackgroundTransparency=1,Image=ICONOS,ImageRectOffset=Vector2.new((idx%5)*200,math.floor(idx/5)*200),ImageRectSize=Vector2.new(200,200),ScaleType=Enum.ScaleType.Fit},card)
   else crear("TextLabel",{Position=UDim2.fromScale(.04,.08),Size=UDim2.fromScale(.92,.39),BackgroundTransparency=1,Text="❄",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(211,240,255)},card) end
   crear("TextLabel",{Position=UDim2.fromScale(.03,.5),Size=UDim2.fromScale(.94,.23),BackgroundTransparency=1,Text=d.poseido and "TUYO" or (d.precio and ("❄ "..d.precio) or "PRÓXIMAMENTE"),TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.fromRGB(241,238,220)},card)
   crear("TextLabel",{Position=UDim2.fromScale(.02,.74),Size=UDim2.fromScale(.96,.23),BackgroundTransparency=1,Text=d.nombre,TextScaled=true,TextWrapped=true,Font=Enum.Font.Gotham,TextColor3=Color3.new(1,1,1)},card)
   card.Activated:Connect(function()
    if seleccion==d.id then abrirDialogo(d)
    else seleccion=d.id; vista(d) end
   end)
  end
 end
 mision.Activated:Connect(function()
  local good,si,msg=pcall(function() return remote:InvokeServer("reclamar_mision") end)
  estadoVista.Text=good and tostring(msg or (si and "Misión reclamada" or "No disponible")) or "No se pudo conectar"
  if good and si then actualizar() end
 end)
 back.Activated:Connect(function() pagina=math.max(1,pagina-1); seleccion=nil; dibujar() end)
 nextb.Activated:Connect(function() pagina=math.min(math.max(1,math.ceil(#estado.catalogo/premiosPorPagina)),pagina+1); seleccion=nil; dibujar() end)
 volver.Activated:Connect(cerrarDialogo)
 canjear.Activated:Connect(function()
  if not seleccion then return end
  local good,si,msg=pcall(function() return remote:InvokeServer("canjear",seleccion) end)
  mensaje.Text=good and tostring(msg or (si and "Canjeado" or "No disponible")) or "No se pudo conectar"
  if good and si then
   actualizar(); dibujar()
   canjearTexto.Text="TUYO ✓"; canjearGrad.Color=ColorSequence.new(Color3.fromRGB(78,84,96),Color3.fromRGB(46,50,60)); canjearBorde.Color=Color3.fromRGB(150,156,170)
  end
 end)
 exit.Activated:Connect(M.cerrar)
 -- 19/12 (Nick: poder girar el personaje): arrastrar el dedo (o el mouse) sobre la escena gira el maniquí
 local zona=crear("Frame",{Name="Girar",Position=UDim2.fromScale(.2,.14),Size=UDim2.fromScale(.6,.44),BackgroundTransparency=1,Active=true,ZIndex=0},gui)
 local UIS=game:GetService("UserInputService")
 local arrastre,ultimoX
 zona.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then arrastre=i; ultimoX=i.Position.X end
 end)
 local c1=UIS.InputChanged:Connect(function(i)
  if not arrastre or not scene then return end
  if i==arrastre or (arrastre.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement) then
   local dx=i.Position.X-(ultimoX or i.Position.X); ultimoX=i.Position.X
   if scene.girar then scene.girar(dx*.012) end
  end
 end)
 local c2=UIS.InputEnded:Connect(function(i) if i==arrastre or i.UserInputType==Enum.UserInputType.MouseButton1 then arrastre=nil end end)
 gui.Destroying:Connect(function() c1:Disconnect(); c2:Disconnect() end)
 dibujar()
 return true
end
return M