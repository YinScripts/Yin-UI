-- YinSubirVFX v1 (Nick): sube a Roblox el pack de texturas VFX de assets/vfx (Yin-UI) como Decal con la API key autorizada
-- y saca el ID de la IMAGEN de cada uno (el que va en ParticleEmitter.Texture, Beam.Texture, ImageLabel.Image).
-- Se corre en el ejecutor (Delta). Guarda el resultado en YinModelos/vfx_ids.json (y lo imprime). Si un archivo ya esta en el
-- json, no lo vuelve a subir (se puede correr de nuevo si se corta).
-- la API key se lee del ejecutor (la misma de la guia del conector); si no esta, poner getgenv().YinVFX_Key = "..." antes de correrlo
local KEY = (getgenv and getgenv().YinVFX_Key) or (isfile and isfile("YinModelos/apikey.txt") and readfile("YinModelos/apikey.txt")) or ""
KEY = KEY:gsub("%s", "")
assert(KEY ~= "", "falta la API key: YinModelos/apikey.txt o getgenv().YinVFX_Key")
local USER_ID = "9549448191"
local BASE = "https://raw.githubusercontent.com/YinScripts/Yin-UI/main/assets/vfx/"
local SALIDA = "YinModelos/vfx_ids.json"
local SOLO = (getgenv and getgenv().YinVFX_Solo) or nil -- lista de nombres para subir solo esos (nil = todos)
local HS = game:GetService("HttpService")
local req = request or http_request or (syn and syn.request)
assert(req, "el ejecutor no tiene request")

local function leerJson()
	local ok, t = pcall(function() return HS:JSONDecode(readfile(SALIDA)) end)
	return (ok and type(t) == "table") and t or {}
end
local ids = leerJson()
local function guardar()
	pcall(function() if not isfolder("YinModelos") then makefolder("YinModelos") end end)
	writefile(SALIDA, HS:JSONEncode(ids))
end

-- lista.txt: "nombre.png | TIPO | para que sirve"
local lista = {}
local okL, txt = pcall(function() return game:HttpGet(BASE .. "lista.txt") end)
assert(okL and txt, "no pude bajar lista.txt")
for linea in txt:gmatch("[^\r\n]+") do
	local nombre, tipo, uso = linea:match("^%s*([%w_]+)%.png%s*|%s*(%u+)%s*|%s*(.-)%s*$")
	if nombre then lista[#lista + 1] = {nombre = nombre, tipo = tipo, uso = uso} end
end
print("[YinSubirVFX] " .. #lista .. " texturas en la lista")

local function subir(nombre, png)
	local B = "YinVFX" .. HS:GenerateGUID(false):gsub("-", "")
	local pedido = HS:JSONEncode({assetType = "Decal", displayName = "VFX " .. nombre, description = "Textura VFX blanca (Yin)",
		creationContext = {creator = {userId = USER_ID}}})
	local cuerpo = "--" .. B .. "\r\nContent-Disposition: form-data; name=\"request\"\r\nContent-Type: application/json\r\n\r\n" .. pedido
		.. "\r\n--" .. B .. "\r\nContent-Disposition: form-data; name=\"fileContent\"; filename=\"" .. nombre .. ".png\"\r\nContent-Type: image/png\r\n\r\n" .. png
		.. "\r\n--" .. B .. "--\r\n"
	local r = req({Url = "https://apis.roblox.com/assets/v1/assets", Method = "POST", Headers = {["x-api-key"] = KEY, ["Content-Type"] = "multipart/form-data; boundary=" .. B}, Body = cuerpo})
	if not r or (r.StatusCode ~= 200 and r.StatusCode ~= 201) then return nil, "POST " .. tostring(r and r.StatusCode) .. " " .. tostring(r and r.Body):sub(1, 200) end
	local d = HS:JSONDecode(r.Body)
	local function idDe(x)
		local rr = type(x) == "table" and x.response
		return type(rr) == "table" and (rr.assetId or (type(rr.path) == "string" and rr.path:match("assets/(%d+)"))) or nil
	end
	if d.done and idDe(d) then return tostring(idDe(d)) end
	local op = d.operationId or (type(d.path) == "string" and d.path:match("operations/([%w%-]+)"))
	if not op then return nil, "sin operacion: " .. r.Body:sub(1, 200) end
	for i = 1, 15 do
		task.wait(i < 4 and 1.5 or 3)
		local g = req({Url = "https://apis.roblox.com/assets/v1/operations/" .. op, Method = "GET", Headers = {["x-api-key"] = KEY}})
		if g and g.StatusCode == 200 then
			local x = HS:JSONDecode(g.Body)
			if x.done then
				if idDe(x) then return tostring(idDe(x)) end
				return nil, "termino sin ID: " .. g.Body:sub(1, 200)
			end
		end
	end
	return nil, "Roblox sigue procesando (op " .. op .. ")"
end
-- el ID de la imagen que esta adentro del Decal
local function imagenDe(decalId)
	for _ = 1, 5 do
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. decalId) end)
		local d = ok and objs and objs[1]
		if d then
			local dd = d:IsA("Decal") and d or d:FindFirstChildWhichIsA("Decal", true)
			local tex = dd and dd.Texture
			local id = tex and tostring(tex):match("(%d+)%s*$")
			if id then return id end
		end
		task.wait(3)
	end
	return nil
end

local hechos, fallos = 0, 0
for _, x in ipairs(lista) do
	local elegir = true
	if SOLO then elegir = table.find(SOLO, x.nombre) ~= nil end
	local e = ids[x.nombre]
	if elegir and not (e and e.imagen) then
		local okP, png = pcall(function() return game:HttpGet(BASE .. x.nombre .. ".png") end)
		if not okP or not png or #png < 100 then
			fallos += 1
			warn("[YinSubirVFX] no pude bajar " .. x.nombre)
		else
			local decal = e and e.decal
			local err
			if not decal then decal, err = subir(x.nombre, png) end
			if not decal then
				fallos += 1
				warn("[YinSubirVFX] " .. x.nombre .. ": " .. tostring(err))
			else
				ids[x.nombre] = {decal = decal, tipo = x.tipo, uso = x.uso}
				guardar()
				local img = imagenDe(decal)
				ids[x.nombre].imagen = img
				guardar()
				hechos += 1
				print(("[YinSubirVFX] %s  decal %s  imagen %s"):format(x.nombre, decal, tostring(img)))
			end
		end
		task.wait(1)
	end
end
print(("[YinSubirVFX] listo: %d subidas, %d fallos. Guardado en %s"):format(hechos, fallos, SALIDA))
return ids
