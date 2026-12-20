-- RunNextPasosAgua (19/12, pedido de Nick): pasos en el agua del mapa JUNGLE CRASH. Si el personaje camina dentro del agua
-- (partes "AguaJungla" de workspace/RunNextJungla/Agua), el sonido de correr normal (SoundService/SonidoCorrer, lo maneja
-- EscapeProtoRunAnim) se silencia y suena el chapoteo en su lugar, con gotitas en los pies. Al salir del agua vuelve todo como estaba.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local LP = Players.LocalPlayer

local CHAPOTEO_ID = "rbxassetid://9120609785" -- Water Wading Walking Through Shallow Pool 4 (ProSoundEffects, libreria de Roblox)
local chapoteo = Instance.new("Sound")
chapoteo.Name = "RunNextChapoteo"
chapoteo.SoundId = CHAPOTEO_ID
chapoteo.Looped = true
chapoteo.Volume = 0.55
chapoteo.Parent = SoundService

local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include
local volOriginal = nil
local gotas = nil
local enAgua = false
local tChequeo = 0

local function hacerGotas(hrp)
	local a = Instance.new("Attachment")
	a.Name = "RunNextGotasAgua"
	a.Position = Vector3.new(0, -2.6, 0)
	a.Parent = hrp
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(Color3.fromRGB(210, 235, 245))
	e.LightEmission = 0.2
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.05)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
	e.Lifetime = NumberRange.new(0.25, 0.45)
	e.Speed = NumberRange.new(6, 10)
	e.SpreadAngle = Vector2.new(35, 35)
	e.EmissionDirection = Enum.NormalId.Top
	e.Acceleration = Vector3.new(0, -40, 0)
	e.Rate = 0
	e.Parent = a
	return e
end

local function salir()
	if not enAgua then return end
	enAgua = false
	if chapoteo.IsPlaying then chapoteo:Stop() end
	local sc = SoundService:FindFirstChild("SonidoCorrer")
	if sc and volOriginal then sc.Volume = volOriginal end
	if gotas then gotas.Rate = 0 end
end

RunService.Heartbeat:Connect(function(dt)
	local carpeta = workspace:FindFirstChild("RunNextJungla")
	local agua = carpeta and carpeta:FindFirstChild("Agua")
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not agua or not hrp then salir() return end
	tChequeo = tChequeo - dt
	local sc = SoundService:FindFirstChild("SonidoCorrer")
	if tChequeo <= 0 then
		tChequeo = 0.1
		rayo.FilterDescendantsInstances = {agua}
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -5, 0), rayo)
		local dentro = hit ~= nil
		if dentro and not enAgua then
			enAgua = true
			if sc and sc.Volume > 0 then volOriginal = sc.Volume end
			if not gotas or not gotas.Parent or gotas.Parent.Parent ~= hrp then gotas = hacerGotas(hrp) end
		elseif not dentro then
			salir()
		end
	end
	if enAgua then
		-- el sonido de correr sigue sonando solo cuando el personaje corre: ahi suena el chapoteo en vez del paso normal
		local corriendo = sc and sc.IsPlaying
		if sc then sc.Volume = 0 end
		if corriendo then
			if not chapoteo.IsPlaying then chapoteo:Play() end
			chapoteo.PlaybackSpeed = math.clamp(hrp.AssemblyLinearVelocity.Magnitude / 22, 0.8, 1.35)
			if gotas then gotas.Rate = 22 end
		else
			if chapoteo.IsPlaying then chapoteo:Stop() end
			if gotas then gotas.Rate = 0 end
		end
	end
end)
