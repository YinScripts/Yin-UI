-- YinExec extraer: saca un modelo, un emote de Evade o una animacion y arma un modulo Lua que lo reconstruye.
-- A = { ruta, emote, animacion, nombre, desde }  (antes de esto). Guarda en YinExtraidos/<nombre>.lua
local AS = game:GetService("AssetService")
local G = getgenv()
local avisos = {}
local function aviso(s) if #avisos < 14 and not table.find(avisos, s) then avisos[#avisos + 1] = s end end
local function limpio(s) return (tostring(s or "Extraido"):gsub("[^%w_%-]", "")) end

-- ===== leer un archivo ya extraido por paginas =====
if A.desde then
	local r = "YinExtraidos/" .. limpio(A.nombre) .. ".lua"
	if not isfile(r) then return "No existe " .. r .. ". Extraelo primero." end
	local t = readfile(r)
	local d = math.max(1, math.floor(tonumber(A.desde) or 1))
	return t:sub(d, d + 18999)
end

-- ===== que se extrae =====
local modelo, animId, sonidos, info = nil, nil, {}, {}
local function idDe(x) return tostring(x or ""):match("%d%d%d%d+") end
if A.emote then
	local RS = game:GetService("ReplicatedStorage")
	local items = RS:FindFirstChild("Items")
	if not items then return "Error: emote solo sirve en Evade (no hay ReplicatedStorage.Items)." end
	local q = string.lower((A.emote:gsub("[%s'_%-]", "")))
	local exacto, parecidos = nil, {}
	for _, d in ipairs(items:GetDescendants()) do
		if d:IsA("ModuleScript") then
			local n = string.lower((d.Name:gsub("[%s'_%-]", "")))
			if n:find(q, 1, true) then
				local ok, m = pcall(require, d)
				if ok and type(m) == "table" and type(m.EmoteInfo) == "table" then
					if n == q then exacto = { d, m } break end
					parecidos[#parecidos + 1] = { d, m }
				end
			end
		end
	end
	if not exacto and #parecidos == 1 then exacto = parecidos[1] end
	if not exacto then
		local l = {}
		for i, p in ipairs(parecidos) do if i <= 25 then l[#l + 1] = p[1].Name end end
		return #l > 0 and ("Hay varios emotes con ese nombre, elegi uno: " .. table.concat(l, ", ")) or ("No encontre un emote '" .. A.emote .. "' en Evade.")
	end
	local mod, m = exacto[1], exacto[2]
	info[#info + 1] = "Emote de Evade: " .. tostring(m.AppearanceInfo and m.AppearanceInfo.Name or mod.Name) .. " (" .. mod.Name .. ")" .. (m.AppearanceInfo and m.AppearanceInfo.Creator and (" · creador: " .. tostring(m.AppearanceInfo.Creator)) or "")
	A.nombre = A.nombre or mod.Name
	local s = m.EmoteInfo.Sound
	if type(s) == "table" then for _, v in ipairs(s) do sonidos[#sonidos + 1] = idDe(string.format("%.0f", tonumber(v) or 0)) end elseif s then sonidos[1] = type(s) == "number" and string.format("%.0f", s) or idDe(s) end
	if #sonidos == 0 then for _, d in ipairs(mod:GetDescendants()) do if d:IsA("Sound") and idDe(d.SoundId) then sonidos[#sonidos + 1] = idDe(d.SoundId) end end end
	local an = mod:FindFirstChild("Animations")
	local r6 = an and (an:FindFirstChild("R6") or an)
	-- Evade usa tres formas: Animations/R6/Animation, AnimationClassic o AnimationR6 (y Animation suelta = R15)
	for _, a in ipairs({ r6 and r6:FindFirstChild("Animation") or false, mod:FindFirstChild("AnimationClassic") or false, mod:FindFirstChild("AnimationR6") or false, r6 and r6:FindFirstChildWhichIsA("Animation", true) or false, mod:FindFirstChild("Animation") or false }) do
		if not animId and a and a:IsA("Animation") then
			animId = idDe(a.AnimationId)
			if animId and a.Parent == mod and a.Name == "Animation" then aviso("Solo tiene animacion R15.") end
		end
	end
	local r15 = an and an:FindFirstChild("R15") and an.R15:FindFirstChild("Animation") or (mod:FindFirstChild("AnimationClassic") or mod:FindFirstChild("AnimationR6")) and mod:FindFirstChild("Animation")
	if r15 and idDe(r15.AnimationId) and idDe(r15.AnimationId) ~= animId then info[#info + 1] = "Version R15 de la animacion: " .. idDe(r15.AnimationId) end
	local intro = r6 and r6:FindFirstChild("Intro")
	if intro and idDe(intro.AnimationId) then info[#info + 1] = "Tiene una animacion de entrada aparte: " .. idDe(intro.AnimationId) .. " (extraela con animacion)" end
	local okC, Con = pcall(require, items:FindFirstChild("Content"))
	if okC and type(Con) == "table" and Con.Peek then
		local cc, vacio
		for _ = 1, 40 do
			for _, k in ipairs({ "CharacterClassic", "Character" }) do local ok, v = pcall(Con.Peek, mod, k) if ok and typeof(v) == "Instance" then cc = v break end end
			if cc and cc:FindFirstChild("EmoteModel") then break end
			local okH, hay = pcall(Con.Has, mod, "CharacterClassic")
			if okH and hay == false and not cc then vacio = true break end
			task.wait(0.15)
		end
		modelo = cc and cc:FindFirstChild("EmoteModel")
		if not modelo then aviso((cc or vacio) and "Este emote no usa ningun objeto: solo se extrae la animacion." or "Evade no entrego el contenido del emote (objeto): proba otra vez o entra a una partida.") end
	end
	if animId == nil and not modelo then return "Error: el emote " .. mod.Name .. " no tiene animacion R6 ni objeto para extraer." end
elseif A.ruta then
	local obj = Claude.resolver(A.ruta)
	if typeof(obj) ~= "Instance" then return "Error: no encontre " .. tostring(A.ruta) end
	if obj:IsA("Animation") then animId = idDe(obj.AnimationId) A.nombre = A.nombre or obj.Name
	elseif obj:IsA("KeyframeSequence") then animId = obj A.nombre = A.nombre or obj.Name
	else modelo = obj A.nombre = A.nombre or obj.Name end
	info[#info + 1] = "Origen: " .. obj:GetFullName()
end
if A.animacion == "actual" then
	if not modelo then return "Error: animacion=actual necesita la ruta de un personaje." end
	local mejor
	for _, d in ipairs(modelo:GetDescendants()) do if d:IsA("Animator") then for _, t in ipairs(d:GetPlayingAnimationTracks()) do if t.Animation and (not mejor or t.Priority.Value > mejor.Priority.Value and t.Priority.Value < 1000 or mejor.Priority.Value >= 1000) then mejor = t end end end end
	if not mejor then return "Error: ese personaje no esta reproduciendo ninguna animacion." end
	animId = idDe(mejor.Animation.AnimationId)
	info[#info + 1] = "Animacion que estaba haciendo: " .. animId
	modelo = nil
	A.nombre = A.nombre and (limpio(A.nombre) .. "Anim")
elseif A.animacion then animId = idDe(A.animacion) A.nombre = A.nombre or ("Anim" .. tostring(animId)) end
if not modelo and not animId then return "Error: pasa emote (nombre), ruta (modelo) o animacion (ID)." end
local NOMBRE = limpio(A.nombre)
if NOMBRE == "" then NOMBRE = "Extraido" end

-- ===== valores a texto =====
local function n(v) if v ~= v or v == math.huge or v == -math.huge then return v == math.huge and "math.huge" or "0" end return (string.format("%.6g", v)) end
local function val(v)
	local t = typeof(v)
	if t == "number" then return n(v) elseif t == "boolean" or t == "EnumItem" then return tostring(v)
	elseif t == "Vector3" then return "V(" .. n(v.X) .. "," .. n(v.Y) .. "," .. n(v.Z) .. ")"
	elseif t == "Vector2" then return "Vector2.new(" .. n(v.X) .. "," .. n(v.Y) .. ")"
	elseif t == "CFrame" then
		if (v.Rotation.Position).Magnitude == 0 and v.RightVector:Dot(Vector3.xAxis) > 0.9999999 and v.UpVector:Dot(Vector3.yAxis) > 0.9999999 then return "C(" .. n(v.X) .. "," .. n(v.Y) .. "," .. n(v.Z) .. ")" end
		local c = { v:GetComponents() } for i = 1, 12 do c[i] = n(c[i]) end return "C(" .. table.concat(c, ",") .. ")"
	elseif t == "Color3" then return string.format("RGB(%d,%d,%d)", v.R * 255 + 0.5, v.G * 255 + 0.5, v.B * 255 + 0.5)
	elseif t == "NumberRange" then return "NumberRange.new(" .. n(v.Min) .. "," .. n(v.Max) .. ")"
	elseif t == "NumberSequence" then local s = {} for _, k in ipairs(v.Keypoints) do s[#s + 1] = "{" .. n(k.Time) .. "," .. n(k.Value) .. "," .. n(k.Envelope) .. "}" end return "NS{" .. table.concat(s, ",") .. "}"
	elseif t == "ColorSequence" then local s = {} for _, k in ipairs(v.Keypoints) do s[#s + 1] = string.format("{%s,%d,%d,%d}", n(k.Time), k.Value.R * 255 + 0.5, k.Value.G * 255 + 0.5, k.Value.B * 255 + 0.5) end return "CS{" .. table.concat(s, ",") .. "}"
	elseif t == "string" then return string.format("%q", v) end
	return nil
end

-- ===== modelo =====
local PARTE = { "Size", "Color", "Material", "Transparency", "Reflectance", "CastShadow" }
local LUZ = { "Enabled", "Brightness", "Color", "Range", "Shadows" }
local MESH = { "Scale", "Offset", "VertexColor" }
local PROPS = {
	Part = { "Shape", table.unpack(PARTE) }, MeshPart = { "TextureID", "DoubleSided", table.unpack(PARTE) }, WedgePart = PARTE, CornerWedgePart = PARTE, TrussPart = PARTE,
	SpecialMesh = { "MeshType", "MeshId", "TextureId", table.unpack(MESH) }, BlockMesh = MESH, CylinderMesh = MESH,
	SurfaceAppearance = { "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap", "AlphaMode", "Color" },
	Decal = { "Texture", "Face", "Color3", "Transparency", "ZIndex" }, Texture = { "Texture", "Face", "Color3", "Transparency", "ZIndex", "StudsPerTileU", "StudsPerTileV", "OffsetStudsU", "OffsetStudsV" },
	Attachment = { "CFrame" }, Bone = { "CFrame" },
	ParticleEmitter = { "Enabled", "Texture", "Rate", "Lifetime", "Speed", "Size", "Transparency", "Color", "LightEmission", "LightInfluence", "Brightness", "ZOffset", "Rotation", "RotSpeed", "Acceleration", "Drag", "SpreadAngle", "EmissionDirection", "LockedToPart", "VelocityInheritance", "TimeScale", "Orientation", "Shape", "ShapeStyle", "ShapeInOut", "ShapePartial", "FlipbookLayout", "FlipbookMode", "FlipbookFramerate", "FlipbookStartRandom", "FlipbookBlendFrames", "Squash", "WindAffectsDrag" },
	Beam = { "Enabled", "Texture", "TextureMode", "TextureLength", "TextureSpeed", "Width0", "Width1", "CurveSize0", "CurveSize1", "Segments", "FaceCamera", "Color", "Transparency", "LightEmission", "LightInfluence", "Brightness", "ZOffset" },
	Trail = { "Enabled", "Texture", "TextureMode", "TextureLength", "Lifetime", "MinLength", "MaxLength", "WidthScale", "FaceCamera", "Color", "Transparency", "LightEmission", "LightInfluence", "Brightness" },
	PointLight = LUZ, SpotLight = { "Angle", "Face", table.unpack(LUZ) }, SurfaceLight = { "Angle", "Face", table.unpack(LUZ) },
	Highlight = { "Enabled", "FillColor", "FillTransparency", "OutlineColor", "OutlineTransparency", "DepthMode" },
	Motor6D = { "C0", "C1" }, Weld = { "C0", "C1" }, ManualWeld = { "C0", "C1" }, WeldConstraint = {},
	Sound = { "SoundId", "Volume", "Looped", "PlaybackSpeed" }, Fire = { "Enabled", "Color", "SecondaryColor", "Heat", "Size" }, Smoke = { "Enabled", "Color", "Opacity", "RiseVelocity", "Size" }, Sparkles = { "Enabled", "SparkleColor" },
	Model = {}, Folder = {},
}
local REFS = { Motor6D = { "Part0", "Part1" }, Weld = { "Part0", "Part1" }, ManualWeld = { "Part0", "Part1" }, WeldConstraint = { "Part0", "Part1" }, Beam = { "Attachment0", "Attachment1" }, Trail = { "Attachment0", "Attachment1" } }
local lineas, cuenta, raizNombre, externos = {}, {}, nil, {}
local nParte, mallasU = 0, {}
if modelo then
	local lista, num, saltados = {}, {}, {}
	local function anotar(x, padre)
		local c = x.ClassName
		if x:IsA("PartOperation") then aviso("'" .. x.Name .. "' es una union: Roblox no deja leer su forma, queda como caja.") c = "Part"
		elseif x:IsA("Part") then c = "Part" elseif x:IsA("Accessory") or x:IsA("Accoutrement") or x:IsA("Tool") or x:IsA("Actor") or x:IsA("WorldModel") then c = "Model" end
		if not PROPS[c] then saltados[x.ClassName] = (saltados[x.ClassName] or 0) + 1 c = nil end
		if c and #lista >= 1500 then aviso("Tiene mas de 1500 objetos: se corto ahi. Extrae una parte mas chica.") return end
		if c then lista[#lista + 1] = { x, c, padre } num[x] = #lista padre = #lista end
		for _, h in ipairs(x:GetChildren()) do anotar(h, padre) end
	end
	anotar(modelo, 0)
	local s = {}
	for k, v in pairs(saltados) do s[#s + 1] = k .. " " .. v end
	if #s > 0 then aviso("No se copian: " .. table.concat(s, ", ")) end
	-- raiz: lo que cuelga del personaje; si no, PrimaryPart; si no, la pieza mas grande
	local raiz, fotos = nil, {}
	for _, e in ipairs(lista) do if e[1]:IsA("BasePart") then fotos[e[1]] = e[1].CFrame end end
	for _, e in ipairs(lista) do
		local x = e[1]
		if x:IsA("JointInstance") and x.Part1 and num[x.Part1] and (not x.Part0 or not num[x.Part0]) and (not raiz or x:IsA("Motor6D")) then raiz = x.Part1 end
	end
	if not raiz and modelo:IsA("Model") then raiz = modelo.PrimaryPart end
	if not (raiz and num[raiz]) then raiz = nil for p in pairs(fotos) do if not raiz or p.Size.Magnitude > raiz.Size.Magnitude then raiz = p end end end
	if not raiz then return "Error: " .. modelo:GetFullName() .. " no tiene piezas 3D." end
	local base = fotos[raiz]:Inverse()
	raizNombre = num[raiz]
	local nuevos = {}
	local function porDefecto(c) if nuevos[c] == nil then local ok, i = pcall(Instance.new, c) nuevos[c] = ok and i or false end return nuevos[c] end
	for i, e in ipairs(lista) do
		local x, c = e[1], e[2]
		cuenta[c] = (cuenta[c] or 0) + 1
		local pr, rf, d = {}, {}, porDefecto(c)
		for _, p in ipairs(PROPS[c]) do
			local ok, v = pcall(function() return x[p] end)
			if ok and v ~= nil then
				local t = val(v)
				local ok2, dv = pcall(function() return d and d[p] end)
				if t and (not ok2 or dv == nil or val(dv) ~= t) then pr[#pr + 1] = p .. "=" .. t end
			end
		end
		if fotos[x] then
			nParte += 1
			pr[#pr + 1] = "CFrame=" .. val(base * fotos[x])
			if x:IsA("MeshPart") then local m = idDe(x.MeshId) mallasU[m or "?"] = true rf[#rf + 1] = "Mesh=" .. string.format("%q", m or "") end
		end
		for _, r in ipairs(REFS[c] or {}) do
			local v = x[r]
			if v and num[v] then rf[#rf + 1] = r .. "=" .. num[v] elseif v then rf[#rf + 1] = r .. "=" .. string.format("%q", v.Name) externos[v.Name] = true end
		end
		lineas[i] = "{" .. string.format("%q,%q,%d,{%s},{%s}", c, x.Name, e[3], table.concat(pr, ","), table.concat(rf, ",")) .. "},"
		if i % 60 == 0 then task.wait() end
	end
end

-- ===== animacion =====
local animTxt, animInfo = nil, nil
if animId then
	local seq
	if typeof(animId) == "Instance" then seq = animId animId = "0" else
		local ok, o = pcall(function() return game:GetObjects("rbxassetid://" .. animId) end)
		seq = ok and o and o[1]
	end
	if not seq then aviso("No pude abrir la animacion " .. animId .. " (privada o borrada).")
	elseif not seq:IsA("KeyframeSequence") then aviso("La animacion " .. animId .. " es " .. seq.ClassName .. ": este formato no se puede sacar por cuadros.")
	else
		local ks = seq:GetKeyframes()
		table.sort(ks, function(a, b) return a.Time < b.Time end)
		local pistas, orden, noLineal = {}, {}, false
		for i, k in ipairs(ks) do
			for _, p in ipairs(k:GetDescendants()) do
				if p:IsA("Pose") and p.Weight > 0 then
					local cl = p.Parent.Name .. ">" .. p.Name
					local pi = pistas[cl]
					if not pi then pi = {} pistas[cl] = pi orden[#orden + 1] = cl end
					local x, y, z = p.CFrame:ToOrientation()
					local c = p.CFrame
					pi[i] = string.format("%d,%d,%d,%d,%d,%d", math.round(c.X * 1000), math.round(c.Y * 1000), math.round(c.Z * 1000), math.round(math.deg(x) * 10), math.round(math.deg(y) * 10), math.round(math.deg(z) * 10))
					if p.EasingStyle ~= Enum.PoseEasingStyle.Linear then noLineal = true end
				end
			end
			if i % 40 == 0 then task.wait() end
		end
		if noLineal then aviso("La animacion usa suavizados: entre cuadros se aproxima en linea recta.") end
		table.sort(orden)
		-- pistas que nunca se mueven del cero no aportan
		local filas = {}
		for i, k in ipairs(ks) do
			local f = { tostring(math.round(k.Time * 1000)) }
			for _, cl in ipairs(orden) do f[#f + 1] = pistas[cl][i] or "" end
			filas[#filas + 1] = table.concat(f, ";")
		end
		local largo = ks[#ks].Time
		animTxt = string.format("K.Anim = { Id = %q, Length = %s, Loop = %s, Priority = %q }\nlocal PISTAS = { %s }\n-- milisegundos;una pose por pista: x,y,z en milesimas de stud y rotacion X,Y,Z en decimas de grado\nlocal DATA = [[\n%s\n]]\n", "rbxassetid://" .. animId, n(largo), tostring(seq.Loop), seq.Priority.Name, (function() local q = {} for _, cl in ipairs(orden) do q[#q + 1] = string.format("%q", cl) end return table.concat(q, ", ") end)(), table.concat(filas, "\n"))
		local ev = false
		for _, cl in ipairs(orden) do if cl:find("TorsoRot", 1, true) then ev = true end end
		animInfo = string.format("Animacion %s: %d cuadros, %.2f s, %s, prioridad %s, %d pistas%s", animId, #ks, largo, seq.Loop and "en bucle" or "una vez", seq.Priority.Name, #orden, ev and " (cuerpo R6 de Evade, se convierte sola a un R6 comun)" or "")
	end
	if not animTxt and not modelo then return "Error: " .. table.concat(avisos, " | ") end
end

-- ===== modulo =====
local T = {}
local function w(s) T[#T + 1] = s end
w("-- " .. NOMBRE .. ": extraido con YinExec el " .. os.date("%d/%m/%Y") .. " de " .. tostring(game.PlaceId))
for _, i in ipairs(info) do w("-- " .. i) end
w("-- K.Build() -> Model suelto · K.Attach(personaje) -> lo cuelga, devuelve quitar() · K.Play(personaje) -> objeto + animacion, devuelve parar() · K.ToKeyframeSequence()")
w([==[
local RunService = game:GetService("RunService")
local K = {}
local V, C, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local function NS(t) local k = {} for i, v in ipairs(t) do k[i] = NumberSequenceKeypoint.new(v[1], v[2], v[3]) end return NumberSequence.new(k) end
local function CS(t) local k = {} for i, v in ipairs(t) do k[i] = ColorSequenceKeypoint.new(v[1], RGB(v[2], v[3], v[4])) end return ColorSequence.new(k) end
]==])
do local q = {} for _, s in ipairs(sonidos) do q[#q + 1] = '"rbxassetid://' .. s .. '"' end w("K.Sounds = { " .. table.concat(q, ", ") .. " }") end
if modelo then
	w("local RAIZ = " .. raizNombre .. "\n-- clase, nombre, padre, propiedades, referencias (numero = otro renglon; texto = pieza del personaje)\nlocal NODOS = {")
	w(table.concat(lineas, "\n"))
	w("}")
	w([==[
function K.Build()
    local o = {}
    for i, d in ipairs(NODOS) do
        local x
        if d[1] == "MeshPart" then
            local ok, m = pcall(function() return game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. d[5].Mesh), { CollisionFidelity = Enum.CollisionFidelity.Box }) end)
            x = ok and m or Instance.new("Part")
            if not ok then x.Transparency = 1 warn("[" .. d[2] .. "] no cargo la malla " .. d[5].Mesh) end
        else x = Instance.new(d[1]) end
        x.Name = d[2]
        local bien = true
        for k, v in pairs(d[4]) do if not pcall(function() x[k] = v end) then bien = false end end
        if x:IsA("BasePart") then x.CanCollide, x.CanTouch, x.CanQuery, x.Massless = false, false, false, true end
        if d[1] == "SurfaceAppearance" and not bien and o[d[3]] and o[d[3]]:IsA("MeshPart") and d[4].ColorMap then o[d[3]].TextureID = d[4].ColorMap end
        o[i] = x
    end
    local fuera, unida = {}, {}
    for i, d in ipairs(NODOS) do
        for k, v in pairs(d[5]) do
            if k ~= "Mesh" then
                if type(v) == "number" then o[i][k] = o[v] else fuera[#fuera + 1] = { o[i], k, v } end
            end
        end
        if o[i]:IsA("JointInstance") or o[i]:IsA("WeldConstraint") then for _, k in ipairs({ "Part0", "Part1" }) do if type(d[5][k]) == "number" then unida[o[d[5][k]]] = true end end end
    end
    for i, d in ipairs(NODOS) do if d[3] > 0 then o[i].Parent = o[d[3]] end end
    local m = o[1]
    if not m:IsA("Model") then local g = Instance.new("Model") g.Name = m.Name m.Parent = g m = g end
    for _, x in ipairs(o) do -- piezas sueltas: soldadas a la raiz para que no se caigan
        if x:IsA("BasePart") and x ~= o[RAIZ] and not unida[x] then local s = Instance.new("WeldConstraint") s.Part0, s.Part1 = o[RAIZ], x s.Parent = x end
    end
    m.PrimaryPart = o[RAIZ]
    return m, fuera
end

function K.Attach(char)
    local m, fuera = K.Build()
    local puesto = false
    for _, f in ipairs(fuera) do
        local p = char:FindFirstChild(f[3], true) or (f[3] == "HumanoidRootPart" and char:FindFirstChild("Torso", true))
        if p then f[1][f[2]] = p puesto = true else warn("Falta la pieza " .. f[3] .. " en el personaje") end
    end
    if not puesto then -- no colgaba de nadie: a la mano derecha
        local p = char:FindFirstChild("Right Arm", true) or char:FindFirstChild("RightHand", true) or char:FindFirstChildWhichIsA("BasePart", true)
        local s = Instance.new("Weld") s.Part0, s.Part1, s.C0 = p, m.PrimaryPart, C(0, -p.Size.Y / 2, 0) s.Parent = m
    end
    m.Parent = char
    return function() m:Destroy() end, m
end
]==])
else w("function K.Attach() return function() end end\n") end
if animTxt then
	w(animTxt)
	w([==[
local PISTA = {} -- "Padre>Pieza" -> lista de { tiempo, CFrame }
for linea in DATA:gmatch("[^\n]+") do
    local c = linea:split(";")
    for i, cl in ipairs(PISTAS) do
        local v = c[i + 1]
        if v and v ~= "" then
            local q = v:split(",")
            PISTA[cl] = PISTA[cl] or {}
            table.insert(PISTA[cl], { tonumber(c[1]) / 1000, C(q[1] / 1000, q[2] / 1000, q[3] / 1000) * CFrame.fromOrientation(math.rad(q[4] / 10), math.rad(q[5] / 10), math.rad(q[6] / 10)) })
        end
    end
end
local function en(cl, t)
    local l = PISTA[cl]
    if not l then return CFrame.identity end
    local i = 1
    while i < #l and l[i + 1][1] <= t do i = i + 1 end
    local a, b = l[i], l[i + 1]
    if not b or t <= a[1] then return a[2] end
    return a[2]:Lerp(b[2], (t - a[1]) / (b[1] - a[1]))
end
K.PoseAt = en
local EVADE = PISTA["HumanoidRootPart>TorsoRot"] ~= nil -- Evade usa dos piezas intermedias que un R6 comun no tiene
local function cuerpo(t)
    local torso = en("HumanoidRootPart>TorsoRot", t)
    local tr = torso * en("TorsoRot>Torso", t)
    local brazos = torso * en("TorsoRot>ArmRot", t) * C(0, 0.5, 0)
    return {
        HumanoidRootPart = CFrame.identity, Torso = tr,
        Head = tr * C(0, 1, 0) * en("Torso>Head", t) * C(0, 0.5, 0),
        ["Left Arm"] = brazos * C(-1, 0, 0) * en("ArmRot>Left Arm", t) * C(-0.5, -0.5, 0),
        ["Right Arm"] = brazos * C(1, 0, 0) * en("ArmRot>Right Arm", t) * C(0.5, -0.5, 0),
        ["Left Leg"] = torso * C(-0.5, -1, 0) * en("TorsoRot>Left Leg", t) * C(0, -1, 0),
        ["Right Leg"] = torso * C(0.5, -1, 0) * en("TorsoRot>Right Leg", t) * C(0, -1, 0),
    }
end
local function uniones(char)
    local l = {}
    for _, m in ipairs(char:GetDescendants()) do if m:IsA("Motor6D") and m.Part0 and m.Part1 then l[#l + 1] = m end end
    return l
end
local function pose(m, t, cu) -- Transform que le toca a cada union
    local a, b = m.Part0.Name, m.Part1.Name
    if PISTA[a .. ">" .. b] and not (cu and cu[a] and cu[b]) then return en(a .. ">" .. b, t) end
    if cu and cu[a] and cu[b] then return m.C0:Inverse() * cu[a]:Inverse() * cu[b] * m.C1 end
    return nil
end
function K.Play(char)
    local quitar = K.Attach(char)
    local l, t, con = uniones(char), 0, nil
    local convertir = EVADE and not char:FindFirstChild("TorsoRot", true)
    local snd
    if #K.Sounds > 0 then snd = Instance.new("Sound") snd.SoundId = K.Sounds[math.random(1, #K.Sounds)] snd.Volume = 0.5 snd.Parent = char:FindFirstChildWhichIsA("BasePart") or char snd:Play() end
    con = RunService.Stepped:Connect(function(_, dt)
        if not char.Parent then con:Disconnect() return end
        t = t + dt
        local x = K.Anim.Loop and t % math.max(K.Anim.Length, 0.001) or math.min(t, K.Anim.Length)
        local cu = convertir and cuerpo(x) or nil
        for _, m in ipairs(l) do local p = pose(m, x, cu) if p then m.Transform = p end end
    end)
    return function()
        con:Disconnect()
        for _, m in ipairs(l) do pcall(function() m.Transform = CFrame.identity end) end
        if snd then snd:Destroy() end
        quitar()
    end
end
function K.ToKeyframeSequence(char) -- con un R6 comun convierte la de Evade; sin personaje devuelve la original
    local seq = Instance.new("KeyframeSequence")
    seq.Name, seq.Loop, seq.Priority = "Anim", K.Anim.Loop, Enum.AnimationPriority[K.Anim.Priority]
    local convertir = EVADE and char and not char:FindFirstChild("TorsoRot", true)
    local l = convertir and uniones(char)
    for linea in DATA:gmatch("[^\n]+") do
        local t = tonumber(linea:match("^%d+")) / 1000
        local k = Instance.new("Keyframe") k.Time = t
        local hechas = {}
        local function nodo(nom) if not hechas[nom] then local p = Instance.new("Pose") p.Name = nom p.Weight = 0 hechas[nom] = p end return hechas[nom] end
        local function unir(a, b, cf) local p = nodo(b) p.CFrame = cf p.Weight = 1 p.Parent = nodo(a) end
        if convertir then local cu = cuerpo(t) for _, m in ipairs(l) do local p = pose(m, t, cu) if p then unir(m.Part0.Name, m.Part1.Name, p) end end
        else for cl in pairs(PISTA) do local a, b = cl:match("^(.-)>(.+)$") unir(a, b, en(cl, t)) end end
        for _, p in pairs(hechas) do if not p.Parent then p.Parent = k end end
        k.Parent = seq
    end
    return seq
end
]==])
else w("K.Play = K.Attach\n") end
w("return K")
local txt = table.concat(T, "\n")
local f, err = loadstring(txt)
pcall(function() if not isfolder("YinExtraidos") then makefolder("YinExtraidos") end end)
local ruta = "YinExtraidos/" .. NOMBRE .. ".lua"
writefile(ruta, txt)

-- ===== resumen =====
local R = {}
for _, i in ipairs(info) do R[#R + 1] = i end
if modelo then
	local q = {} for k, v in pairs(cuenta) do q[#q + 1] = k .. " " .. v end table.sort(q)
	local nm = 0 for _ in pairs(mallasU) do nm += 1 end
	local ex = {} for k in pairs(externos) do ex[#ex + 1] = k end
	R[#R + 1] = "Modelo: " .. nParte .. " piezas, " .. nm .. " mallas distintas · " .. table.concat(q, ", ") .. (#ex > 0 and (" · cuelga de: " .. table.concat(ex, ", ")) or "")
end
if animInfo then R[#R + 1] = animInfo end
if #sonidos > 0 then R[#R + 1] = "Sonidos: " .. table.concat(sonidos, ", ") end
R[#R + 1] = "Guardado en el celular: " .. ruta .. " (" .. #txt .. " caracteres, " .. math.ceil(#txt / 19000) .. " paginas" .. (f and ", sintaxis OK" or ", ERROR DE SINTAXIS: " .. tostring(err)) .. ")"
R[#R + 1] = "Para leer el codigo: extraer con nombre=" .. NOMBRE .. " y desde=1, 19001, 38001... Para usarlo: local K = loadstring(readfile('" .. ruta .. "'))()"
if #avisos > 0 then R[#R + 1] = "AVISOS: " .. table.concat(avisos, " | ") end
return table.concat(R, "\n")
