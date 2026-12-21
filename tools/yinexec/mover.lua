-- YinExec: mover / camara / plataforma (las herramientas mandan A = {...} antes de este codigo)
local G = getgenv()
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local P = Players.LocalPlayer
local cam = workspace.CurrentCamera
local function root() local c = P.Character return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart), c and c:FindFirstChildOfClass("Humanoid") end
-- rumbo en grados: 0 = mirando a -Z, positivo = girado a la derecha (como una brujula)
local function yaw(v) return -math.deg(math.atan2(-v.X, -v.Z)) end
local function f1(n) return string.format("%.1f", n) end
local function foto(tag, t0)
	local r, h = root()
	if not r then return tag .. ": sin personaje" end
	local v = r.AssemblyLinearVelocity
	local hv = Vector3.new(v.X, 0, v.Z)
	return string.format("%s t=%ss pos=(%s, %s, %s) vel=%s velY=%s rumbo=%s cam=%s%s", tag, f1(os.clock() - t0), f1(r.Position.X), f1(r.Position.Y), f1(r.Position.Z),
		f1(hv.Magnitude), f1(v.Y), hv.Magnitude > 1 and (f1(yaw(hv)) .. "°") or "-", f1(yaw(cam.CFrame.LookVector)) .. "°", h and (" estado=" .. h:GetState().Name) or "")
end
-- joystick: se reemplaza GetMoveVector del ControlModule (lo que lee el juego); si no existe, Humanoid:Move
local function hookJoy()
	if G.YXJoyCtl then return "control" end
	local ok, ctl = pcall(function() return require(P:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 2)):GetControls() end)
	if ok and type(ctl) == "table" and type(ctl.GetMoveVector) == "function" then
		G.YXJoyOrig = G.YXJoyOrig or ctl.GetMoveVector
		ctl.GetMoveVector = function(self, ...) if G.YXJoyVec then return G.YXJoyVec end return G.YXJoyOrig(self, ...) end
		G.YXJoyCtl = ctl
		return "control"
	end
	return "humanoid"
end

if A.tipo == "mover" then
	local metodo = hookJoy()
	local t0 = os.clock()
	local out = { "metodo=" .. metodo, foto("inicio", t0) }
	local dir = Vector3.new(math.clamp(A.derecha or 0, -1, 1), 0, -math.clamp(A.adelante or 0, -1, 1))
	if dir.Magnitude > 1 then dir = dir.Unit end
	local dur = math.clamp(A.segundos or 1, 0.05, 25)
	local n = math.clamp(math.floor(A.muestras or 4), 1, 20)
	G.YXJoyVec = dir
	-- saltar: en Evade el boton de saltar no usa Humanoid.Jump sino Movement (JumpReact/JumpHeldDown)
	local mv = nil
	if A.saltar then
		pcall(function()
			local cs = require(game:GetService("ReplicatedStorage").Services.Asset.CharacterService)
			local c = cs:GetLocalCharacter()
			if c and c.Movement and type(c.Movement.JumpReact) == "function" then mv = c.Movement end
		end)
		out[1] = out[1] .. " salto=" .. (mv and "Movement de Evade" or "Humanoid.Jump")
	end
	local ultimoSalto = 0
	local conn = RS.Heartbeat:Connect(function()
		local _, h = root()
		if h then
			if metodo == "humanoid" and dir.Magnitude > 0 then h:Move(dir, true) end
			if A.saltar then
				if mv then
					-- probado: soltar (JumpHeldDown=false) y volver a apretar (JumpReact) cada vez que toca el piso
					if h.FloorMaterial ~= Enum.Material.Air and os.clock() - ultimoSalto > 0.2 then
						ultimoSalto = os.clock()
						mv.JumpHeldDown = false
						pcall(mv.JumpReact, mv)
					end
				else h.Jump = true end
			end
		end
	end)
	for i = 1, n do
		task.wait(dur / n)
		out[#out + 1] = foto("t" .. i, t0)
	end
	conn:Disconnect()
	if mv then mv.JumpHeldDown = false end
	if not A.mantener then G.YXJoyVec = nil end
	out[#out + 1] = A.mantener and "joystick sigue apretado (mover con segundos=0 y adelante=0 para soltar)" or "joystick suelto"
	return table.concat(out, "\n")
elseif A.tipo == "camara" then
	local t0 = os.clock()
	local antes = yaw(cam.CFrame.LookVector)
	local objetivo = nil
	if A.mirar_a then
		local f = cam.Focus.Position
		local d = Vector3.new(A.mirar_a[1], A.mirar_a[2], A.mirar_a[3]) - f
		objetivo = yaw(Vector3.new(d.X, 0, d.Z))
	end
	local delta = objetivo and ((objetivo - antes + 540) % 360 - 180) or (A.grados or 0)
	-- grados positivos = girar a la derecha (en CFrame.Angles el angulo positivo gira a la izquierda)
	local rad = math.rad(-delta)
	-- metodo: CameraService de Evade si existe, si no la camara normal
	local svc = nil
	pcall(function()
		local m = game:GetService("ReplicatedStorage"):FindFirstChild("Services")
		m = m and m:FindFirstChild("Client") and m.Client:FindFirstChild("CameraService")
		if m then local s = require(m) if type(s) == "table" and typeof(s.CameraCFrame) == "CFrame" then svc = s end end
	end)
	local pasos = math.max(1, math.floor((A.tiempo or 0) * 60))
	for i = 1, pasos do
		local a = rad / pasos
		if svc then
			local cf = svc.CameraCFrame
			svc.CameraCFrame = CFrame.new(cf.Position) * CFrame.Angles(0, a, 0) * (cf - cf.Position)
		else
			local f = cam.Focus.Position
			cam.CFrame = CFrame.new(f) * CFrame.Angles(0, a, 0) * CFrame.new(-f) * cam.CFrame
		end
		if pasos > 1 then RS.RenderStepped:Wait() end
	end
	task.wait(0.15)
	local despues = yaw(cam.CFrame.LookVector)
	return string.format("metodo=%s antes=%s° despues=%s° pedido=%s°%s", svc and "CameraService" or "Camera", f1(antes), f1(despues), f1(delta),
		math.abs(((despues - antes - delta) + 540) % 360 - 180) > 20 and "  (OJO: la camara no giro lo pedido; el juego la controla de otra forma)" or "")
else -- plataforma
	if G.YXSky then pcall(function() G.YXSky.c:Disconnect() end) pcall(function() G.YXSky.p:Destroy() end) G.YXSky = nil end
	if A.accion == "quitar" then return "plataforma quitada" end
	local r = root()
	if not r then return "sin personaje" end
	local size = math.clamp(A.tamano or 400, 20, 2048)
	local pos = Vector3.new(r.Position.X, A.altura or (r.Position.Y + 600), r.Position.Z)
	local p = Instance.new("Part")
	p.Name = "YinExecPlataforma"; p.Anchored = true; p.Size = Vector3.new(size, 2, size); p.Position = pos
	p.Color = Color3.fromRGB(90, 90, 110); p.Material = Enum.Material.SmoothPlastic; p.Parent = workspace
	local function volver() local rr = root() if rr then rr.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0)); rr.AssemblyLinearVelocity = Vector3.zero end end
	volver()
	local half = size / 2 - 10
	G.YXSky = { p = p, volver = volver, c = RS.Heartbeat:Connect(function()
		local rr = root()
		if not rr then return end
		local d = rr.Position - pos
		if d.Y < -30 or math.abs(d.X) > half or math.abs(d.Z) > half or d.Y > 400 then volver() end
	end) }
	return string.format("plataforma de %dx%d en (%s, %s, %s); si te caes, salis del borde o el juego te teletransporta, volves al centro", size, size, f1(pos.X), f1(pos.Y), f1(pos.Z))
end
