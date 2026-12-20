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

-- 20/12 (Nick: el agua se veia poco profesional): el agua que se ve es agua de Terrain (olas, reflejo y bordes suaves). La pone cada
-- cliente con los datos que deja el servidor en el atributo "Agua" del mapa, porque el menu borra el Terrain al armar cada mapa.
-- Si el Terrain queda vacio con la jungla puesta, se vuelve a llenar.
local HttpService = game:GetService("HttpService")
local AGUA_ALTO = 1.2 -- el agua va del piso (y 0) a 1.2: poco profunda, se camina
local tAgua = 0
local function ponerAgua(carpeta)
	local ok, datos = pcall(function() return HttpService:JSONDecode(carpeta:GetAttribute("Agua") or "") end)
	if not ok or type(datos) ~= "table" then return false end
	local T = workspace.Terrain
	pcall(function()
		T.WaterColor = Color3.fromRGB(58, 104, 92)
		T.WaterTransparency = 0.55
		T.WaterReflectance = 0.6
		T.WaterWaveSize = 0.06
		T.WaterWaveSpeed = 7
	end)
	local agua = Enum.Material.Water
	local function redondo(x, z, r)
		T:FillCylinder(CFrame.new(x, AGUA_ALTO / 2, z), AGUA_ALTO, r, agua)
	end
	for _, rio in ipairs(datos.rios or {}) do
		local pts = rio.pts or {}
		for i = 1, #pts do
			redondo(pts[i][1], pts[i][2], rio.r)
			if i < #pts then
				local a, b = Vector3.new(pts[i][1], AGUA_ALTO / 2, pts[i][2]), Vector3.new(pts[i + 1][1], AGUA_ALTO / 2, pts[i + 1][2])
				T:FillBlock(CFrame.lookAt((a + b) / 2, b), Vector3.new(rio.r * 2, AGUA_ALTO, (b - a).Magnitude), agua)
			end
		end
	end
	for _, c in ipairs(datos.charcos or {}) do redondo(c[1], c[2], c[3]) end
	return true
end
local llenado = false
local function revisarAgua(carpeta)
	if not carpeta or not carpeta:GetAttribute("Agua") then
		-- se fue la jungla: se saca el agua que puso este script (los otros mapas no usan Terrain)
		if llenado then llenado = false; pcall(function() workspace.Terrain:Clear() end) end
		return
	end
	local vacio = true
	pcall(function() vacio = workspace.Terrain:CountCells() == 0 end)
	if vacio then llenado = ponerAgua(carpeta) end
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
	tAgua = tAgua - dt
	if tAgua <= 0 then
		tAgua = 1
		revisarAgua(carpeta)
	end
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
