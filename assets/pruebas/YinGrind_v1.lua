-- YinGrind v1 (prototipo para Yin Yang): GRIND en barandas, cercas, tuberias y bordes de pared delgados.
-- Caes (o saltas) sobre una pieza larga y delgada -> el personaje queda enganchado y se desliza a lo largo con chispas,
-- ganando velocidad (mas en bajada). Saltar = salis disparado hacia arriba con la velocidad (+10%). Al final del riel, salis volando.
-- Usa la misma forma que Yin Yang para mover: DataRegistry "Velocity" (x90) + Constraints BaseMover, dentro de Movement.Update.
local Players, RS, RunService, WS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), workspace
local LP = Players.LocalPlayer
local ENV = (getgenv and getgenv()) or _G
local G = ENV.YinGrindState2 or {}
ENV.YinGrindState2 = G
G.On = true
G.MinSpeed, G.Gain, G.Cap, G.JumpUp = 28, 8, 120, 48
G.Altura = 3.6 -- alto del HumanoidRootPart sobre el riel (medido parado en Evade: 3.6; con menos el hitbox choca y te empuja al costado)
G.Lateral = true -- postura de costado (como en skate)
local U = 90
local ray = RaycastParams.new(); ray.FilterType = Enum.RaycastFilterType.Exclude; pcall(function() ray.IgnoreWater = true end)

local function filtro(char)
	local l = {char, WS.CurrentCamera}
	for _, n in ipairs({"Players", "Rigs", "Effects"}) do local f = WS:FindFirstChild(n); if f then l[#l + 1] = f end end
	local m = WS:FindFirstChild("Map"); local ig = m and m:FindFirstChild("Ignore"); if ig then l[#l + 1] = ig end
	ray.FilterDescendantsInstances = l
end

-- eje largo de la pieza si es un riel: largo >= 8, ancho <= 1.8, con la cara de arriba casi horizontal
local function ejeRiel(p)
	if not p:IsA("BasePart") or not p.CanCollide then return nil end
	local s, cf = p.Size, p.CFrame
	local ejes = {{cf.RightVector, s.X}, {cf.UpVector, s.Y}, {cf.LookVector, s.Z}}
	table.sort(ejes, function(a, b) return a[2] > b[2] end)
	local largo, medio, corto = ejes[1], ejes[2], ejes[3]
	if largo[2] < 8 then return nil end
	if math.abs(largo[1].Y) > 0.6 then return nil end -- no postes verticales
	-- ancho horizontal: de los dos ejes restantes, el que sea mas horizontal
	local horiz = (math.abs(medio[1].Y) < math.abs(corto[1].Y)) and medio or corto
	local vert = (horiz == medio) and corto or medio
	if horiz[2] > 1.8 then return nil end
	if math.abs(vert[1].Y) < 0.6 then return nil end
	local arriba = vert[1].Y > 0 and vert[1] or -vert[1]
	return largo[1].Unit, largo[2], arriba, vert[2]
end

local function fx(root, on)
	local a = root:FindFirstChild("YinGrindFX")
	if not a then
		a = Instance.new("Attachment"); a.Name = "YinGrindFX"; a.Position = Vector3.new(0, -3, 0); a.Parent = root
		local e = Instance.new("ParticleEmitter"); e.Name = "Chispas"
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(255, 220, 120), Color3.fromRGB(255, 120, 40))
		e.LightEmission = 1; e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, .3), NumberSequenceKeypoint.new(1, 0)})
		e.Lifetime = NumberRange.new(.15, .35); e.Speed = NumberRange.new(10, 22); e.SpreadAngle = Vector2.new(60, 60)
		e.Acceleration = Vector3.new(0, -60, 0); e.Rate = 0; e.Parent = a
		local l = Instance.new("PointLight"); l.Name = "Luz"; l.Color = Color3.fromRGB(255, 170, 80); l.Range = 9; l.Brightness = 0; l.Parent = a
		local s = Instance.new("Sound"); s.Name = "Raspado"; s.SoundId = "rbxassetid://9125686089"; s.Looped = true; s.Volume = .35; s.Parent = a
	end
	a.Chispas.Rate = on and 90 or 0
	a.Luz.Brightness = on and 2.5 or 0
	if on and not a.Raspado.IsPlaying then a.Raspado:Play() elseif not on then a.Raspado:Stop() end
end

-- cartel chico abajo al centro: GRIND, combo, metros y velocidad; y la camara abre un poco el FOV
local function hud(on)
	local pg = LP:FindFirstChildOfClass("PlayerGui"); if not pg then return end
	local g = pg:FindFirstChild("YinGrindHUD")
	if not g then
		g = Instance.new("ScreenGui"); g.Name = "YinGrindHUD"; g.ResetOnSpawn = false; g.IgnoreGuiInset = true; g.DisplayOrder = 50; g.Parent = pg
		local t = Instance.new("TextLabel"); t.Name = "T"; t.AnchorPoint = Vector2.new(.5, 1); t.Position = UDim2.new(.5, 0, .82, 0)
		t.Size = UDim2.fromOffset(320, 46); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.TextScaled = true
		t.TextColor3 = Color3.fromRGB(255, 214, 120); t.TextStrokeTransparency = .35; t.Parent = g
		local gr = Instance.new("UIGradient", t); gr.Color = ColorSequence.new(Color3.fromRGB(255, 236, 170), Color3.fromRGB(255, 140, 60)); gr.Rotation = 90
	end
	local t = g.T
	if on then
		t.TextTransparency = 0; t.TextStrokeTransparency = .35
		t.Text = string.format("GRIND x%d  ·  %d m  ·  %d", G.combo or 1, math.floor((G.recorrido or 0) / 3.57), math.floor(G.speed or 0))
		G.hudHasta = os.clock() + 1.2
	elseif G.hudHasta and os.clock() > G.hudHasta then
		t.TextTransparency = math.min(1, t.TextTransparency + .08); t.TextStrokeTransparency = math.min(1, t.TextStrokeTransparency + .08)
	end
	local cam = WS.CurrentCamera
	if cam then
		G.fovBase = G.fovBase or cam.FieldOfView
		if on then cam.FieldOfView = cam.FieldOfView + ((G.fovBase + 10) - cam.FieldOfView) * .15 end
	end
end
G.hud = hud

local function soltar(self, root, saltar)
	local v = G.dir * G.speed
	if saltar then v = v * 1.1 end
	G.grinding = false; G.cool = os.clock() + (saltar and .35 or .25); G.soltoEn = os.clock()
	local cam = WS.CurrentCamera
	if cam and G.fovBase then task.spawn(function() for _ = 1, 20 do if G.grinding then return end cam.FieldOfView = cam.FieldOfView + (G.fovBase - cam.FieldOfView) * .2 task.wait() end end) end
	pcall(function()
		self.DataRegistry:Set("Velocity", Vector3.new(v.X, 0, v.Z) * U)
		self.Constraints:Update({BaseMover = {PlaneVelocity = Vector2.new(v.X * U, v.Z * U) / U}})
	end)
	local vy = saltar and G.JumpUp or math.max(10, v.Y)
	root.AssemblyLinearVelocity = Vector3.new(v.X, vy, v.Z)
	-- el juego pisa la subida en los frames siguientes: se sostiene unos frames (restando la gravedad)
	G.subida, G.subidaT = vy, os.clock()
	fx(root, false)
end

local function paso(self, dt)
	local char = self.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if not G.On then if G.grinding then soltar(self, root, false) end return end
	local reg = self.DataRegistry
	if not G.grinding then
		hud(false)
		if G.subida then
			local t = os.clock() - G.subidaT
			if t > .12 then G.subida = nil
			else
				local quiere = G.subida - WS.Gravity * t
				local v = root.AssemblyLinearVelocity
				if v.Y < quiere then root.AssemblyLinearVelocity = Vector3.new(v.X, quiere, v.Z) end
			end
		end
		if G.cool and os.clock() < G.cool then return end
		if root.AssemblyLinearVelocity.Y > 8 then return end -- subiendo: todavia no
		filtro(char)
		-- el hitbox de Evade es mas ancho que un riel: con un rayo del centro casi nunca se toca. Se usa un bloque de 2.4 x 2.4
		local hit = WS:Blockcast(CFrame.new(root.Position), Vector3.new(2.4, .4, 2.4), Vector3.new(0, -3.8, 0), ray)
		if not hit or hit.Normal.Y < .6 then return end
		local eje, largo, arriba, alto = ejeRiel(hit.Instance)
		if not eje then return end
		local vel = reg:Get("Velocity"); vel = typeof(vel) == "Vector3" and vel / U or Vector3.zero
		local h = Vector3.new(vel.X, 0, vel.Z)
		if h.Magnitude < 12 then return end
		local s = h:Dot(Vector3.new(eje.X, 0, eje.Z)) >= 0 and 1 or -1
		G.part, G.eje, G.largo, G.arriba, G.alto = hit.Instance, eje * s, largo, arriba, alto
		G.dir = G.eje; G.speed = math.max(G.MinSpeed, h.Magnitude * 1.05)
		G.grinding = true; G.t0 = os.clock()
		-- combo: engancharse a otro riel antes de 1.5 s de soltar el anterior suma 1
		G.combo = (G.soltoEn and os.clock() - G.soltoEn < 1.5) and (G.combo or 1) + 1 or 1
		if G.combo == 1 then G.recorrido = 0 end
		G.saltoPrevio = self.JumpHeldDown == true
		fx(root, true)
	end
	-- enganchado
	local p = G.part
	if not p or not p.Parent then soltar(self, root, false) return end
	local centro = p.Position + G.arriba * (G.alto / 2)
	local rel = root.Position - centro
	local t = rel:Dot(G.eje)
	if math.abs(t) > G.largo / 2 + .5 then soltar(self, root, false) return end -- fin del riel: sale volando
	-- velocidad: gana con el tiempo y con la bajada
	local bajada = -G.eje.Y
	G.speed = math.clamp(G.speed + (G.Gain + bajada * 60) * dt, 12, G.Cap)
	local dentroRiel = centro + G.eje * t
	local destino = dentroRiel + Vector3.new(0, G.Altura, 0)
	local nuevo = destino + G.eje * G.speed * dt
	local frente = Vector3.new(G.eje.X, 0, G.eje.Z).Unit
	local mira = G.Lateral and Vector3.new(-frente.Z, 0, frente.X) or frente
	root.CFrame = CFrame.lookAt(nuevo, nuevo + mira)
	G.recorrido = (G.recorrido or 0) + G.speed * dt
	if G.hud then G.hud(true) end
	root.AssemblyLinearVelocity = G.eje * G.speed
	pcall(function()
		reg:Set("Velocity", Vector3.new(G.eje.X, 0, G.eje.Z) * G.speed * U)
		self.Constraints:Update({BaseMover = {PlaneVelocity = Vector2.new(G.eje.X, G.eje.Z) * G.speed}})
	end)
	-- saltar: nueva pulsacion
	local salto = self.JumpHeldDown == true
	if salto and not G.saltoPrevio and os.clock() - G.t0 > .12 then soltar(self, root, true) return end
	G.saltoPrevio = salto
end

G.paso = paso
-- 20/12: Evade ya NO llama Movement.Update (se probo contando llamadas): cada frame llama DoFunction, UpdateTerms, SetState...
-- Se engancha DoFunction (despues del juego), con dt medido aca.
if not G.hooked then
	local Movement = require(RS.Objects.Game.Character.Client.Movement)
	local old = Movement.DoFunction
	Movement.DoFunction = function(self, ...)
		local r = table.pack(old(self, ...))
		if self.Character and self.Character == LP.Character then
			local ahora = os.clock(); local dt = math.clamp(ahora - (G.ultimo or ahora), 1 / 240, 1 / 15); G.ultimo = ahora
			G.mov = self
			local ok, err = pcall(G.paso, self, dt)
			if not ok and G.lastErr ~= err then G.lastErr = err; warn("[YinGrind] " .. tostring(err)) end
		end
		return table.unpack(r, 1, r.n)
	end
	G.hooked = true
end
print("[YinGrind] listo")
