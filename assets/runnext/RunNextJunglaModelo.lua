-- RunNextJunglaModelo (19/12, pedido de Nick): mapa 12 JUNGLE CRASH. Lo usa el SERVIDOR (ServidorIAMapa551): carga los 2 packs de
-- modelos 3D (hechos por codigo, ver Modelos3DGuia/generador/jungla.py) con InsertService, guarda una plantilla por objeto en
-- ServerStorage y arma workspace/RunNextJungla: suelo con textura, rios y charcos poco profundos (agua sin colision), objetos,
-- arboles al azar con semilla fija, selva espesa AFUERA de los limites y montañas de fondo con imagenes (como Evade).
local SS = game:GetService("ServerStorage")
local IS = game:GetService("InsertService")

local PACKS = {95829324064454, 124879033846896, 130092878461046} -- JunglaNatural, JunglaObjetos (19/12), JunglaAgua (20/12: el agua como una sola malla plana)
local TEX = {madera = 71241699768280, paja = 113568975444563, chapa_militar = 92216088486485, oxido = 89538512656828,
	roca = 77603095125031, corteza = 125070200522580}
local PASTO, BARRO = 109850963981384, 132766680161452
local MONTANAS = {87758123872247, 96387744974219, 110428635638729, 105915525818857}
local ALTO = {Palmera = 23.307, ArbolSelva = 37.879, Helecho = 1.585, Arbusto = 5.057, Roca = 4.68, RocaGrande = 8.58, TroncoCaido = 4.351, Jeep = 6.202, Camioneta = 7.003, Auto = 4.759, Avion = 13.164, Casita = 13.931, Muelle = 3.7, Puente = 4.2, Cajas = 4.5, Barriles = 3.2}
local Y = {Muelle = -1.5, Avion = -2.5} -- el muelle tiene los postes hundidos en el agua. 20/12 (Nick: el avion flotaba): la rueda rota marcaba el piso; se hunde 2.5
local CHOCA = {Avion = true, Casita = true, Jeep = true, Camioneta = true, Auto = true, Roca = true, RocaGrande = true,
	TroncoCaido = true, Cajas = true, Barriles = true, Puente = true, Muelle = true}
local SOLO_TRONCO = {Palmera = true, ArbolSelva = true} -- en los arboles solo choca el tronco
local AGUA_Y = 0.9 -- altura del agua (el personaje camina con los pies adentro)
local LAYOUT = { -- generado por jungla_final.py (Modelos3DGuia)
rios = {
  {r = 13, {-300, -150}, {-200, -110}, {-120, -80}, {-70, -55}, {-30, -35}, {5, -30}, {45, -15}, {85, 15}, {125, 50}, {175, 70}, {300, 95}},
  {r = 10, {-25, -36}, {-45, 10}, {-70, 60}, {-80, 110}, {-120, 170}, {-170, 300}},
  {r = 9, {65, 0}, {95, -45}, {125, -95}, {160, -150}, {230, -300}},
},
charcos = {{-15, -50, 28}, {28, -35, 20}, {-135, 30, 20}, {110, -15, 15}, {140, 140, 20}, {-150, -170, 18}, {40, -140, 14}, {185, 10, 12}, {-180, -30, 14}, {60, 110, 13}, {-60, -130, 12}, {190, -200, 14}, {-200, 120, 16}},
objetos = {
  {"Avion", 10, 10, 20},
  {"Puente", 55, -7.5, -36.9},
  {"Puente", -100, -70, -26.6},
  {"Puente", -75, 85, -101.3},
  {"Puente", 110, -70, 59},
  {"Puente", 140, 56, -21.8},
  {"Puente", -140, 222, -111},
  {"Muelle", -135, 52, 180},
  {"Muelle", 140, 124, 0},
  {"Muelle", -200, 106, 0},
  {"Casita", -75, -5, 60},
  {"Casita", -105, 70, 120},
  {"Casita", 80, -65, -30},
  {"Casita", 80, 85, 200},
  {"Casita", -35, 95, 160},
  {"Casita", 140, 25, 250},
  {"Casita", -185, -135, 40},
  {"Casita", 175, -110, -60},
  {"Jeep", -28, 22, 35},
  {"Camioneta", 48, 30, -20},
  {"Auto", -50, -85, 110},
  {"Camioneta", -200, -60, 70},
  {"Auto", 160, -60, 15},
  {"Jeep", 70, 155, 130},
  {"Auto", -90, 180, -40},
  {"Jeep", 120, -180, 80},
  {"Cajas", -22, 2, 0},
  {"Barriles", 36, 12, 0},
  {"Cajas", -88, 12, 30},
  {"Barriles", -92, 82, 0},
  {"Cajas", 92, -78, 50},
  {"Cajas", 30, 40, 15},
  {"Barriles", -10, 30, 40},
  {"Cajas", 150, 35, 0},
  {"Barriles", -172, -138, 10},
},
}


local function plantillas()
	local f = SS:FindFirstChild("RunNextJunglaPlantillas")
	if f and f:GetAttribute("Listo") then return f end
	if f then
		while not f:GetAttribute("Listo") do task.wait(0.2) end
		return f
	end
	f = Instance.new("Folder")
	f.Name = "RunNextJunglaPlantillas"
	f.Parent = SS
	local function extremos(q, mn, mx)
		local cf, s = q.CFrame, q.Size / 2
		local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
		local e = Vector3.new(math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z,
			math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z,
			math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z)
		local p = cf.Position
		return Vector3.new(math.min(mn.X, p.X - e.X), math.min(mn.Y, p.Y - e.Y), math.min(mn.Z, p.Z - e.Z)),
			Vector3.new(math.max(mx.X, p.X + e.X), math.max(mx.Y, p.Y + e.Y), math.max(mx.Z, p.Z + e.Z))
	end
	for _, id in ipairs(PACKS) do
		local ok, cont = pcall(function() return IS:LoadAsset(id) end)
		if not ok or not cont then
			warn("[JUNGLE CRASH] no se pudo cargar el pack " .. id .. ": " .. tostring(cont))
		else
			local grupos = {}
			for _, q in ipairs(cont:GetDescendants()) do
				if q:IsA("MeshPart") then
					local ob, mat = q.Name:match("^(%a+)_(.+)$")
					if ob then
						grupos[ob] = grupos[ob] or {}
						table.insert(grupos[ob], {q, mat})
					end
				end
			end
			for ob, lista in pairs(grupos) do
				local m = Instance.new("Model")
				m.Name = ob
				local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
				for _, e in ipairs(lista) do
					local q, mat = e[1], e[2]
					q.Anchored = true
					q.CanTouch = false
					q.Material = Enum.Material.SmoothPlastic
					q.Reflectance = 0
					q.Color = Color3.new(1, 1, 1)
					if TEX[mat] then q.TextureID = "rbxassetid://" .. TEX[mat] end
					q:SetAttribute("Material", mat)
					local choca = CHOCA[ob] == true
					if SOLO_TRONCO[ob] then choca = (mat == "corteza") end
					if ob == "Puente" and mat ~= "madera" then choca = false end
					q.CanCollide = choca
					q.CanQuery = choca
					mn, mx = extremos(q, mn, mx)
					q.Parent = m
				end
				local raiz = Instance.new("Part")
				raiz.Name = "Raiz"
				raiz.Size = Vector3.new(0.2, 0.2, 0.2)
				raiz.Transparency = 1
				raiz.Anchored = true
				raiz.CanCollide, raiz.CanTouch, raiz.CanQuery = false, false, false
				raiz.CFrame = CFrame.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
				raiz.Parent = m
				m.PrimaryPart = raiz
				local h = mx.Y - mn.Y
				if ALTO[ob] and h > 0 then pcall(function() m:ScaleTo(m:GetScale() * ALTO[ob] / h) end) end
				m:PivotTo(CFrame.new())
				m.Parent = f
			end
			cont:Destroy()
		end
	end
	f:SetAttribute("Listo", true)
	print("[JUNGLE CRASH] plantillas listas: " .. #f:GetChildren() .. " objetos")
	return f
end

-- distancia de un punto a un tramo de rio
local function distTramo(x, z, a, b)
	local abx, abz = b[1] - a[1], b[2] - a[2]
	local t = math.clamp(((x - a[1]) * abx + (z - a[2]) * abz) / (abx * abx + abz * abz), 0, 1)
	local px, pz = a[1] + abx * t, a[2] + abz * t
	return math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
end
local function enAgua(x, z, margen)
	for _, rio in ipairs(LAYOUT.rios) do
		for i = 1, #rio - 1 do
			if distTramo(x, z, rio[i], rio[i + 1]) < rio.r + margen then return true end
		end
	end
	for _, c in ipairs(LAYOUT.charcos) do
		if (x - c[1]) ^ 2 + (z - c[2]) ^ 2 < (c[3] + margen) ^ 2 then return true end
	end
	return false
end

return function()
	local viejo = workspace:FindFirstChild("RunNextJungla")
	if viejo then viejo:Destroy() end
	local P = plantillas()
	local mapa = Instance.new("Folder")
	mapa.Name = "RunNextJungla"

	local function parte(padre, nombre, tam, cf, color, material, transp)
		local p = Instance.new("Part")
		p.Name = nombre
		p.Size = tam
		p.CFrame = cf
		p.Anchored = true
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Transparency = transp or 0
		p.CastShadow = false
		p.Parent = padre
		return p
	end
	local function textura(p, id, studs, cara)
		local t = Instance.new("Texture")
		t.Texture = "rbxassetid://" .. id
		t.Face = cara or Enum.NormalId.Top
		t.StudsPerTileU, t.StudsPerTileV = studs, studs
		t.Parent = p
	end

	-- ===== suelo =====
	local suelo = parte(mapa, "Suelo", Vector3.new(2048, 1, 2048), CFrame.new(0, -0.5, 0), Color3.fromRGB(120, 150, 100), Enum.Material.SmoothPlastic)
	textura(suelo, PASTO, 26)

	-- ===== agua: rios (tramos + uniones redondas) y charcos. Lecho de barro con colision; agua sin colision (CanQuery para los pasos) =====
	local carpetaAgua = Instance.new("Folder")
	carpetaAgua.Name = "Agua"
	carpetaAgua.Parent = mapa
	local COL_BARRO, COL_AGUA = Color3.fromRGB(150, 120, 95), Color3.fromRGB(70, 125, 130)
	local function redondo(x, z, r)
		local cf = CFrame.new(x, 0, z) * CFrame.Angles(0, 0, math.rad(90))
		local b = parte(mapa, "Orilla", Vector3.new(0.2, (r + 2.5) * 2, (r + 2.5) * 2), cf + Vector3.new(0, 0.02, 0), COL_BARRO, Enum.Material.Mud)
		b.CanCollide = false
		b.Shape = Enum.PartType.Cylinder
		local a = parte(carpetaAgua, "AguaJungla", Vector3.new(0.2, r * 2, r * 2), cf + Vector3.new(0, AGUA_Y - 0.1, 0), COL_AGUA, Enum.Material.SmoothPlastic, 1)
		a.Shape = Enum.PartType.Cylinder
		a.Reflectance = 0.25
		a.CanCollide, a.CanTouch = false, false
	end
	for _, rio in ipairs(LAYOUT.rios) do
		for i = 1, #rio do
			redondo(rio[i][1], rio[i][2], rio.r)
			if i < #rio then
				local a, b = Vector3.new(rio[i][1], 0, rio[i][2]), Vector3.new(rio[i + 1][1], 0, rio[i + 1][2])
				local largo = (b - a).Magnitude
				local cf = CFrame.lookAt((a + b) / 2, b)
				local o = parte(mapa, "Orilla", Vector3.new((rio.r + 2.5) * 2, 0.2, largo), cf + Vector3.new(0, 0.02, 0), COL_BARRO, Enum.Material.Mud)
				o.CanCollide = false
				textura(o, BARRO, 14)
				local w = parte(carpetaAgua, "AguaJungla", Vector3.new(rio.r * 2, 0.2, largo), cf + Vector3.new(0, AGUA_Y - 0.1, 0), COL_AGUA, Enum.Material.SmoothPlastic, 1)
				w.Reflectance = 0.25
				w.CanCollide, w.CanTouch = false, false
			end
		end
	end
	for _, c in ipairs(LAYOUT.charcos) do redondo(c[1], c[2], c[3]) end
	-- 20/12 (Nick: el agua se veia poco profesional y el agua de Terrain hacia bultos): las partes de agua quedan invisibles (solo sirven
	-- para los pasos) y el agua que se ve es UNA malla plana sin solapes (generador/jungla_agua.py, mismo dibujo de rios y charcos).
	local tAgua = P:FindFirstChild("AguaJungla")
	if tAgua then
		local m = tAgua:Clone()
		local _, tamA = m:GetBoundingBox()
		if tamA.X > 1 and math.abs(tamA.X - 625.96) > 1 then pcall(function() m:ScaleTo(m:GetScale() * 625.96 / tamA.X) end) end
		m:PivotTo(CFrame.new(0, AGUA_Y, 0.5)) -- centro de la malla (JunglaAgua_info.json)
		for _, q in ipairs(m:GetDescendants()) do
			if q:IsA("MeshPart") then
				q.Color = Color3.fromRGB(78, 140, 140)
				q.Material = Enum.Material.Glass
				q.Transparency = 0.3
				q.Reflectance = 0.15
				q.CastShadow = false
				q.CanCollide, q.CanQuery, q.CanTouch = false, false, false
			end
		end
		m.Parent = carpetaAgua.Parent
	end

	-- ===== objetos fijos =====
	local ocupado = {}
	local function poner(ob, x, z, giro, escala, y)
		local t = P:FindFirstChild(ob)
		if not t then return end
		local m = t:Clone()
		if escala and escala ~= 1 then pcall(function() m:ScaleTo(m:GetScale() * escala) end) end
		m:PivotTo(CFrame.new(x, y or Y[ob] or 0, z) * CFrame.Angles(0, math.rad(giro or 0), 0))
		m.Parent = mapa
		return m
	end
	local RADIO = {Avion = 34, Casita = 12, Puente = 14, Muelle = 10, Jeep = 8, Camioneta = 9, Auto = 8, Cajas = 5, Barriles = 5}
	for _, o in ipairs(LAYOUT.objetos) do
		poner(o[1], o[2], o[3], o[4])
		table.insert(ocupado, {o[2], o[3], RADIO[o[1]] or 8})
	end
	local function libre(x, z, m)
		if math.abs(x) < 32 and z > 120 and z < 190 then return false end -- salida
		for _, q in ipairs(ocupado) do
			if (x - q[1]) ^ 2 + (z - q[2]) ^ 2 < (q[3] + m) ^ 2 then return false end
		end
		return true
	end

	-- ===== vegetacion adentro (semilla fija: todos ven lo mismo) =====
	local rnd = Random.new(1912)
	local n, intentos = 0, 0
	while n < 130 and intentos < 4000 do
		intentos = intentos + 1
		local x, z = rnd:NextNumber(-250, 250), rnd:NextNumber(-250, 250)
		local r = rnd:NextNumber()
		local ob = (r < 0.3 and "ArbolSelva") or (r < 0.55 and "Palmera") or (r < 0.75 and "Arbusto") or "Helecho"
		local margen = (ob == "ArbolSelva" and 9) or (ob == "Palmera" and 4) or 3
		if not enAgua(x, z, margen) and libre(x, z, margen) then
			poner(ob, x, z, rnd:NextNumber(0, 360), rnd:NextNumber(0.85, 1.2))
			table.insert(ocupado, {x, z, margen})
			n = n + 1
			if n % 30 == 0 then task.wait() end
		end
	end
	-- rocas y troncos (las rocas tambien pueden quedar en el agua)
	for i = 1, 30 do
		local x, z = rnd:NextNumber(-245, 245), rnd:NextNumber(-245, 245)
		local ob = (i <= 8 and "TroncoCaido") or (i <= 14 and "RocaGrande") or "Roca"
		if libre(x, z, 8) and not (ob == "TroncoCaido" and enAgua(x, z, 6)) then
			poner(ob, x, z, rnd:NextNumber(0, 360), rnd:NextNumber(0.8, 1.25))
			table.insert(ocupado, {x, z, 8})
		end
	end

	-- ===== afuera de los limites: selva espesa (sin colision: los limites ya frenan) =====
	local afuera = Instance.new("Folder")
	afuera.Name = "Afuera"
	afuera.Parent = mapa
	local k = 0
	while k < 320 do
		local x, z = rnd:NextNumber(-470, 470), rnd:NextNumber(-470, 470)
		if math.max(math.abs(x), math.abs(z)) > 268 and not enAgua(x, z, 6) then
			local r = rnd:NextNumber()
			local ob = (r < 0.55 and "ArbolSelva") or (r < 0.85 and "Palmera") or "RocaGrande"
			local m = poner(ob, x, z, rnd:NextNumber(0, 360), rnd:NextNumber(1.0, 1.6))
			if m then
				m.Parent = afuera
				for _, q in ipairs(m:GetDescendants()) do
					if q:IsA("BasePart") then q.CanCollide, q.CanQuery = false, false end
				end
			end
			k = k + 1
			if k % 40 == 0 then task.wait() end
		end
	end

	-- ===== montañas de fondo (4 paneles que miran al centro) =====
	local DIST, ANCHO, ALTOM = 1000, 2000, 420
	local lados = {Vector3.new(0, 0, -DIST), Vector3.new(DIST, 0, 0), Vector3.new(0, 0, DIST), Vector3.new(-DIST, 0, 0)}
	for i, pos in ipairs(lados) do
		local centro = Vector3.new(0, ALTOM / 2 - 40, 0)
		local p = parte(mapa, "MontanasFondo", Vector3.new(ANCHO, ALTOM, 1), CFrame.lookAt(pos + centro, centro), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, 1)
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		local d = Instance.new("Decal")
		d.Texture = "rbxassetid://" .. MONTANAS[i]
		d.Face = Enum.NormalId.Front
		d.Parent = p
	end

	mapa.Parent = workspace
	print("[JUNGLE CRASH] mapa armado: " .. n .. " plantas adentro, " .. k .. " afuera")
	return mapa
end
