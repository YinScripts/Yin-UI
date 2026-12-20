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
 local mision=crear("TextButton",{Name="MisionDiaria",Position=UDim2.fromScale(.80,.04),Size=UDim2.fromScale(.18,.10),BackgroundColor3=Color3.fromRGB(38,88,75),Text="",TextScaled=true,TextWrapped=true,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1)},gui); redondear(mision)
 local function textoMision()
  local m=estado.mision
  if not m then mision.Text="Misión diaria"; return end
  mision.Text=m.cobrada and "Misión reclamada" or (m.completa and "Reclamar 40 Copos" or "Sobrevive una ronda\n+40 Copos")
 end
 textoMision()
 local exit=crear("TextButton",{Name="Exit",Position=UDim2.fromScale(.42,.925),Size=UDim2.fromScale(.16,.065),BackgroundColor3=Color3.fromRGB(190,40,52),Text="EXIT",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1)},gui); redondear(exit)
 local strip=crear("Frame",{Name="Premios",Position=UDim2.fromScale(.03,.715),Size=UDim2.fromScale(.94,.2),BackgroundColor3=Color3.fromRGB(12,14,20),BackgroundTransparency=.55},gui); redondear(strip)
 local titulo=crear("TextLabel",{Name="Rango",Position=UDim2.fromScale(.4,.612),Size=UDim2.fromScale(.2,.034),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.GothamMedium,TextColor3=Color3.fromRGB(205,208,218)},gui)
 local back=crear("TextButton",{Name="Anterior",Position=UDim2.fromScale(.005,.12),Size=UDim2.fromScale(.055,.78),BackgroundColor3=Color3.fromRGB(60,69,76),Text="<",TextScaled=true,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold},strip); redondear(back)
 local nextb=crear("TextButton",{Name="Siguiente",Position=UDim2.fromScale(.94,.12),Size=UDim2.fromScale(.055,.78),BackgroundColor3=Color3.fromRGB(60,69,76),Text=">",TextScaled=true,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold},strip); redondear(nextb)
 local contenido=crear("Frame",{Name="Tarjetas",Position=UDim2.fromScale(.065,.06),Size=UDim2.fromScale(.87,.9),BackgroundTransparency=1},strip)
 crear("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(.006,0)},contenido)
 local dialogo=crear("Frame",{Name="Confirmar",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.45),Size=UDim2.fromScale(.38,.34),BackgroundColor3=Color3.fromRGB(28,30,36),BackgroundTransparency=.07,Visible=false},gui); redondear(dialogo); borde(dialogo,Color3.fromRGB(220,212,191))
 local nombre=crear("TextLabel",{Position=UDim2.fromScale(.05,.08),Size=UDim2.fromScale(.9,.22),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1)},dialogo)
 crear("TextLabel",{Position=UDim2.fromScale(.05,.32),Size=UDim2.fromScale(.9,.13),BackgroundTransparency=1,Text="Creador: RunNext",TextScaled=true,Font=Enum.Font.Gotham,TextColor3=Color3.fromRGB(210,210,210)},dialogo)
 local mensaje=crear("TextLabel",{Position=UDim2.fromScale(.05,.48),Size=UDim2.fromScale(.9,.14),BackgroundTransparency=1,Text="",TextScaled=true,Font=Enum.Font.Gotham,TextColor3=Color3.fromRGB(255,218,160)},dialogo)
 local volver=crear("TextButton",{Position=UDim2.fromScale(.06,.70),Size=UDim2.fromScale(.4,.22),BackgroundColor3=Color3.fromRGB(74,74,78),Text="BACK",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1)},dialogo); redondear(volver)
 local canjear=crear("TextButton",{Position=UDim2.fromScale(.54,.70),Size=UDim2.fromScale(.4,.22),BackgroundColor3=Color3.fromRGB(38,135,94),Text="REDEEM",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1)},dialogo); redondear(canjear)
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
    if seleccion==d.id then nombre.Text=d.nombre; mensaje.Text=d.poseido and "Ya tienes este premio" or (d.disponible and ("❄ "..tostring(d.precio)) or "Todavía no disponible"); dialogo.Visible=true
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
 volver.Activated:Connect(function() dialogo.Visible=false end)
 canjear.Activated:Connect(function()
  if not seleccion then return end
  local good,si,msg=pcall(function() return remote:InvokeServer("canjear",seleccion) end)
  mensaje.Text=good and tostring(msg or (si and "Canjeado" or "No disponible")) or "No se pudo conectar"
  if good and si then actualizar(); dibujar() end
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