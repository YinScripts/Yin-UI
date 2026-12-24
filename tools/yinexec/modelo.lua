-- YinExec ver_modelo: abre las mallas y texturas de un objeto 3D (EditableMesh / EditableImage) y las manda enteras al Worker.
-- Deja un texto: LEN=<n> si hay que traerlo por partes (__YXMOD), o MANDADO si pudo mandarlo de una.
local P = __PARAMS__
local HS, AS = game:GetService("HttpService"), game:GetService("AssetService")
local t0 = os.clock()
local avisos = {}
local function aviso(s) if #avisos < 12 then avisos[#avisos + 1] = s end end
local function uri(id) local n = tostring(id or ""):match("%d%d%d%d+") return n and ("rbxassetid://" .. n) or (tostring(id or "") ~= "" and tostring(id) or nil) end

-- ===== que objeto =====
local obj, propio
if P.id then
	local ok, l = pcall(function() return game:GetObjects("rbxassetid://" .. P.id) end)
	if ok and l and #l > 0 then
		if #l == 1 then obj = l[1] else obj = Instance.new("Model") for _, x in ipairs(l) do x.Parent = obj end end
	else
		local ok2, p = pcall(function() return AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. P.id)) end)
		if not ok2 then error("No pude abrir el ID " .. P.id .. ": no es una malla que se pueda leer ni un modelo publico (" .. tostring(p):sub(1, 120) .. ")", 0) end
		obj = p
		if P.textura then obj.TextureID = "rbxassetid://" .. P.textura end
	end
	propio = true
elseif P.ruta == "mirando" then
	local cam = workspace.CurrentCamera
	local prm = RaycastParams.new()
	prm.FilterType = Enum.RaycastFilterType.Exclude
	prm.FilterDescendantsInstances = { game.Players.LocalPlayer.Character }
	local h = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 1000, prm)
	if not h then error("La camara no apunta a ningun objeto.", 0) end
	obj = h.Instance:FindFirstAncestorWhichIsA("Model") or h.Instance
	if obj == workspace then obj = h.Instance end
else
	obj = Claude.resolver(P.ruta)
end
if typeof(obj) ~= "Instance" then error("No encontre " .. tostring(P.ruta), 0) end

-- ===== piezas =====
local lista = {}
if obj:IsA("BasePart") then lista[1] = obj end
for _, d in ipairs(obj:GetDescendants()) do if d:IsA("BasePart") and not d:IsA("Terrain") then lista[#lista + 1] = d end end
if #lista == 0 then error((obj.Name) .. " (" .. obj.ClassName .. ") no tiene piezas 3D adentro.", 0) end
local total, ocultas = #lista, 0
local usar = {}
for _, p in ipairs(lista) do
	if P.pieza and not p.Name:lower():find(P.pieza:lower(), 1, true) then continue end
	if p.Transparency >= 0.99 and not P.ocultas then ocultas += 1 continue end
	usar[#usar + 1] = p
end
if #usar == 0 then error("Ninguna pieza visible" .. (P.pieza and (" con '" .. P.pieza .. "' en el nombre") or "") .. ". Hay " .. total .. " piezas y " .. ocultas .. " invisibles (proba con ocultas=true).", 0) end
local MAXP = 400
if #usar > MAXP then
	table.sort(usar, function(a, b) return a.Size.Magnitude > b.Size.Magnitude end)
	aviso("Tiene " .. #usar .. " piezas: se muestran las " .. MAXP .. " mas grandes. Usa pieza o una ruta mas adentro.")
	for i = #usar, MAXP + 1, -1 do usar[i] = nil end
end

-- foto de todas las posiciones en el mismo instante (si se mueve, igual sale armado)
local cfs = {}
for _, p in ipairs(usar) do cfs[p] = p.CFrame end
local pivote = obj:IsA("PVInstance") and obj:GetPivot() or cfs[usar[1]]
do -- pivote lejos de las piezas (pasa con los cuerpos que arma Evade): se usa el torso o la pieza mas grande
	local cen, may = Vector3.zero, usar[1]
	for _, p in ipairs(usar) do cen += cfs[p].Position / #usar if p.Size.Magnitude > may.Size.Magnitude then may = p end end
	local radio = 0
	for _, p in ipairs(usar) do radio = math.max(radio, (cfs[p].Position - cen).Magnitude + p.Size.Magnitude / 2) end
	if (pivote.Position - cen).Magnitude > radio * 3 + 5 then
		local ref
		for _, n in ipairs({ "Torso", "UpperTorso", "HumanoidRootPart" }) do local q = obj:FindFirstChild(n, true) if q and cfs[q] then ref = q break end end
		ref = ref or may
		pivote = cfs[ref]
		aviso("El pivote del modelo esta lejos de sus piezas: se mide desde '" .. ref.Name .. "'.")
	end
end

-- ===== datos binarios =====
local trozos, tam = {}, 0
local function meter(b, n) trozos[#trozos + 1] = { b, n } local o = tam tam += n return o end
local ult = os.clock()
local function respirar() if os.clock() - ult > 0.05 then task.wait() ult = os.clock() end end

-- abre todas las mallas y texturas a la vez (la espera es de red); lo que no llegue a tiempo se abre despues de a una
local pre, faltan = {}, 0
local function abrir(id, imagen)
	id = uri(id)
	local k = id and ((imagen and "i" or "m") .. id)
	if not id or pre[k] ~= nil then return end
	pre[k] = false
	faltan += 1
	task.spawn(function()
		local ok, x = pcall(function() if imagen then return AS:CreateEditableImageAsync(Content.fromUri(id)) end return AS:CreateEditableMeshAsync(Content.fromUri(id)) end)
		pre[k] = { ok, x }
		faltan -= 1
	end)
end
local function tomar(id, imagen)
	local k = (imagen and "i" or "m") .. id
	local x = pre[k]
	if x then pre[k] = nil return x[1], x[2] end
	return pcall(function() if imagen then return AS:CreateEditableImageAsync(Content.fromUri(id)) end return AS:CreateEditableMeshAsync(Content.fromUri(id)) end)
end
do
	local nm, ni = 0, 0
	for _, p in ipairs(usar) do
		local sm = p:FindFirstChildWhichIsA("SpecialMesh")
		local sa = p:FindFirstChildOfClass("SurfaceAppearance")
		local a, b = nil, nil
		if p:IsA("MeshPart") then a = p.MeshId b = p.TextureID if sa then pcall(function() if sa.ColorMap ~= "" then b = sa.ColorMap end end) end
		elseif sm and sm.MeshType == Enum.MeshType.FileMesh then a, b = sm.MeshId, sm.TextureId end
		if a and nm < 40 then nm += 1 abrir(a, false) end
		if b and ni < 14 then ni += 1 abrir(b, true) end
	end
	local lim = os.clock() + 8
	while faltan > 0 and os.clock() < lim do task.wait() end
end
local tRed = os.clock() - t0

local mallas, porMalla, tris = {}, {}, 0
local MAXT = P.maxt or 160000
local function malla(id)
	id = uri(id)
	if not id then return nil end
	if porMalla[id] ~= nil then local i = porMalla[id] if i then tris += mallas[i].nt end return i or nil end
	porMalla[id] = false
	if tris > MAXT then aviso("Muy pesado: desde " .. id .. " en adelante las mallas nuevas salen como cajas.") return nil end
	local ok, em = tomar(id, false)
	if not ok then aviso("No pude abrir la malla " .. id .. ": " .. tostring(em):sub(1, 90)) return nil end
	local bien, err = pcall(function()
		local caras = em:GetFaces()
		local V, N, U, C = {}, {}, {}, {}
		local nV, nN, nU, nC = 0, 0, 0, 0
		local pV, pN, pU, pC = {}, {}, {}, {}
		local clave, idx, orden = {}, table.create(#caras * 3), {}
		local n, blanco = 0, true
		local mn, mx = Vector3.one * math.huge, Vector3.one * -math.huge
		local un, ux = Vector2.one * math.huge, Vector2.one * -math.huge
		for _, f in ipairs(caras) do
			local a, b, c, d = em:GetFaceVertices(f), em:GetFaceNormals(f), em:GetFaceUVs(f), em:GetFaceColors(f)
			for k = 1, 3 do
				local vi, ni, ui, ci = V[a[k]], N[b[k]], U[c[k]], C[d[k]]
				if not vi then nV += 1 vi = nV V[a[k]] = vi local q = em:GetPosition(a[k]) pV[vi] = q mn = mn:Min(q) mx = mx:Max(q) end
				if not ni then nN += 1 ni = nN N[b[k]] = ni pN[ni] = em:GetNormal(b[k]) or Vector3.yAxis end
				if not ui then nU += 1 ui = nU U[c[k]] = ui local q = em:GetUV(c[k]) or Vector2.zero pU[ui] = q un = un:Min(q) ux = ux:Max(q) end
				if not ci then nC += 1 ci = nC C[d[k]] = ci local q = em:GetColor(d[k]) or Color3.new(1, 1, 1) pC[ci] = q if q.R + q.G + q.B < 2.98 then blanco = false end end
				local key = vi + ni * 262144 + ui * 68719476736
				local m = clave[key]
				if not m or (not blanco and orden[m][4] ~= ci) then n += 1 m = n clave[key] = m orden[m] = { vi, ni, ui, ci } end
				idx[#idx + 1] = m - 1
			end
			respirar()
		end
		local s = mx - mn
		local us = ux - un
		local paso = blanco and 13 or 16
		local vb = buffer.create(n * paso)
		local function q16(v, a, l) return l > 1e-9 and math.clamp(math.round((v - a) / l * 65535), 0, 65535) or 0 end
		for i, o in ipairs(orden) do
			local e = (i - 1) * paso
			local p, nn, uu = pV[o[1]], pN[o[2]], pU[o[3]]
			buffer.writeu16(vb, e, q16(p.X, mn.X, s.X)) buffer.writeu16(vb, e + 2, q16(p.Y, mn.Y, s.Y)) buffer.writeu16(vb, e + 4, q16(p.Z, mn.Z, s.Z))
			buffer.writei8(vb, e + 6, math.clamp(math.round(nn.X * 127), -127, 127)) buffer.writei8(vb, e + 7, math.clamp(math.round(nn.Y * 127), -127, 127)) buffer.writei8(vb, e + 8, math.clamp(math.round(nn.Z * 127), -127, 127))
			buffer.writeu16(vb, e + 9, q16(uu.X, un.X, us.X)) buffer.writeu16(vb, e + 11, q16(uu.Y, un.Y, us.Y))
			if not blanco then local c = pC[o[4]] buffer.writeu8(vb, e + 13, math.round(math.clamp(c.R, 0, 1) * 255)) buffer.writeu8(vb, e + 14, math.round(math.clamp(c.G, 0, 1) * 255)) buffer.writeu8(vb, e + 15, math.round(math.clamp(c.B, 0, 1) * 255)) end
		end
		respirar()
		local ib = buffer.create(#idx * 4)
		for i, v in ipairs(idx) do buffer.writeu32(ib, (i - 1) * 4, v) end
		local M = { id = id, nv = n, nt = #caras, vr = nV, mn = { mn.X, mn.Y, mn.Z }, mx = { mx.X, mx.Y, mx.Z }, un = { un.X, un.Y }, ux = { ux.X, ux.Y }, col = not blanco, ov = meter(vb, n * paso), oi = meter(ib, #idx * 4) }
		mallas[#mallas + 1] = M
		porMalla[id] = #mallas
		tris += #caras
	end)
	pcall(function() em:Destroy() end)
	if not bien then aviso("Error leyendo la malla " .. id .. ": " .. tostring(err):sub(1, 90)) end
	return porMalla[id] or nil
end

local texs, porTex = {}, {}
local RES = P.res or 256
local function textura(id)
	id = uri(id)
	if not id then return nil end
	if porTex[id] ~= nil then return porTex[id] or nil end
	porTex[id] = false
	if #texs >= 14 then aviso("Mas de 14 texturas: algunas piezas salen con su color liso.") return nil end
	local ok, ei = tomar(id, true)
	if not ok then aviso("No pude abrir la textura " .. id .. ": " .. tostring(ei):sub(1, 90)) return nil end
	local bien, err = pcall(function()
		local w, h = ei.Size.X, ei.Size.Y
		local src = ei:ReadPixelsBuffer(Vector2.zero, ei.Size)
		local k = math.max(1, math.ceil(math.max(w, h) / RES))
		local W, H = math.max(1, w // k), math.max(1, h // k)
		local dst = src
		if k > 1 then
			dst = buffer.create(W * H * 4)
			local s2 = math.min(k, 2) -- 2x2 muestras por pixel: alcanza y es rapido
			for y = 0, H - 1 do
				for x = 0, W - 1 do
					local r, g, b, al = 0, 0, 0, 0
					for j = 0, s2 - 1 do for i = 0, s2 - 1 do
						local o = ((y * k + j * k // 2) * w + x * k + i * k // 2) * 4
						r += buffer.readu8(src, o) g += buffer.readu8(src, o + 1) b += buffer.readu8(src, o + 2) al += buffer.readu8(src, o + 3)
					end end
					local o, n = (y * W + x) * 4, s2 * s2
					buffer.writeu8(dst, o, r // n) buffer.writeu8(dst, o + 1, g // n) buffer.writeu8(dst, o + 2, b // n) buffer.writeu8(dst, o + 3, al // n)
				end
				respirar()
			end
		end
		texs[#texs + 1] = { id = id, w = W, h = H, ow = w, oh = h, o = meter(dst, W * H * 4) }
		porTex[id] = #texs
	end)
	pcall(function() ei:Destroy() end)
	if not bien then aviso("Error leyendo la textura " .. id .. ": " .. tostring(err):sub(1, 90)) end
	return porTex[id] or nil
end

local function hex(c) return string.format("%02x%02x%02x", math.round(math.clamp(c.R, 0, 1) * 255), math.round(math.clamp(c.G, 0, 1) * 255), math.round(math.clamp(c.B, 0, 1) * 255)) end
local function v3(v) return { v.X, v.Y, v.Z } end
local piezas = {}
for _, p in ipairs(usar) do
	local e = { n = p.Name, cl = p.ClassName, sz = v3(p.Size), cf = { cfs[p]:GetComponents() }, c = hex(p.Color), mat = p.Material.Name, tr = p.Transparency, rf = p.Reflectance, pa = p.Parent and p.Parent.Name }
	local sa = p:FindFirstChildOfClass("SurfaceAppearance")
	local function deSA() if not sa then return end local ok, id = pcall(function() return sa.ColorMap end) if ok and id ~= "" then e.sa = 1 pcall(function() e.sc = hex(sa.Color) end) return id end end
	if p:IsA("MeshPart") then
		e.f = "malla"
		e.mid = p.MeshId
		e.m = malla(p.MeshId)
		e.ms = v3(p.MeshSize)
		local tid = deSA() or p.TextureID
		e.tid = tid ~= "" and tid or nil
		e.t = textura(tid)
	elseif p:IsA("Part") then
		e.f = p.Shape.Name
		local sm = p:FindFirstChildWhichIsA("DataModelMesh")
		if sm then
			local tipo = sm:IsA("SpecialMesh") and sm.MeshType or nil
			e.es, e.of = v3(sm.Scale), v3(sm.Offset)
			local vc = sm.VertexColor
			if tipo == Enum.MeshType.FileMesh then
				e.f, e.mid, e.m, e.ms = "malla", sm.MeshId, malla(sm.MeshId), nil
				e.tid = sm.TextureId ~= "" and sm.TextureId or nil
				e.t = textura(sm.TextureId)
				if e.t then e.vc = { vc.X, vc.Y, vc.Z } end
				e.sm = 1
			elseif tipo then e.f = tipo.Name end
		end
	elseif p:IsA("WedgePart") then e.f = "Wedge"
	elseif p:IsA("CornerWedgePart") then e.f = "CornerWedge"
	elseif p:IsA("PartOperation") then e.f = "Union" aviso("'" .. p.Name .. "' es una union: Roblox no deja leer su forma, sale como caja.")
	else e.f = "Block" end
	local dc = {}
	for _, d in ipairs(p:GetChildren()) do if d:IsA("Decal") and #dc < 4 then dc[#dc + 1] = d.Face.Name .. " " .. d.Texture end end
	if #dc > 0 then e.dc = dc end
	piezas[#piezas + 1] = e
	respirar()
end

-- marco del modelo: su pivote (o el de la pieza)
local base = pivote
if P.mundo then base = CFrame.new(base.Position) end
local extra = {}
for _, d in ipairs(obj:GetDescendants()) do local c = d.ClassName if c == "ParticleEmitter" or c == "Beam" or c == "Trail" or c == "PointLight" or c == "SpotLight" or c == "Motor6D" or c == "Weld" or c == "WeldConstraint" or c == "Bone" or c == "Attachment" or c == "Decal" or c == "Sound" then extra[c] = (extra[c] or 0) + 1 end end
local junto = buffer.create(math.max(tam, 1))
do local o = 0 for _, t in ipairs(trozos) do buffer.copy(junto, o, t[1], 0, t[2]) o += t[2] end end
local ruta = propio and ("ID " .. P.id) or obj:GetFullName()
local cab = HS:JSONEncode({ n = obj.Name, cl = obj.ClassName, ruta = ruta, base = { base:GetComponents() }, total = total, ocultas = ocultas, piezas = piezas, mallas = mallas, texs = texs, avisos = avisos, extra = extra, tam = tam, tred = math.floor(tRed * 100) / 100, t = math.floor((os.clock() - t0) * 100) / 100 })
local b64
pcall(function() b64 = buffer.tostring(game:GetService("EncodingService"):Base64Encode(junto)) end)
if not b64 then b64 = (crypt and (crypt.base64encode or (crypt.base64 and crypt.base64.encode)) or base64_encode)(buffer.tostring(junto)) end
for _, x in pairs(pre) do if x and x[1] then pcall(function() x[2]:Destroy() end) end end
if propio then pcall(function() obj:Destroy() end) end
local txt = cab .. "\n" .. b64
if P.sid and P.url then
	local ok, r = pcall(function()
		local tk = readfile("YinExec_token.txt"):gsub("%s", "")
		return request({ Url = P.url .. tk .. "/resultado", Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = HS:JSONEncode({ id = P.sid, ok = true, texto = txt }) })
	end)
	if ok and r and r.StatusCode == 200 then print("MANDADO " .. #txt) return end
end
getgenv().__YXMOD = txt
print("LEN=" .. #txt)
