-- YinExec 1.4: yin_opcion, recargar_yin, comparar, buscar_codigo, esperar, errores, reentrar (A = {...} antes de esto)
local G = getgenv()
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local HS = game:GetService("HttpService")
local P = Players.LocalPlayer
local function f1(n) return string.format("%.1f", n) end

-- ventana viva de Yin Yang: la que tiene registro de opciones y su ScreenGui sigue puesto
local function ventanas()
	local vivas, todas = {}, {}
	for _, t in ipairs(getgc(true)) do
		if type(t) == "table" and rawget(t, "_GlobalOptionRegistry") then
			todas[#todas + 1] = t
			local ok, sg = pcall(function() return t.ScreenGui end)
			if ok and typeof(sg) == "Instance" and sg.Parent then vivas[#vivas + 1] = t end
		end
	end
	return vivas, todas
end
local function ventanaViva()
	local vivas = ventanas()
	local mejor = nil
	for _, t in ipairs(vivas) do if not mejor or #t._GlobalOptionRegistry > #mejor._GlobalOptionRegistry then mejor = t end end
	return mejor, #vivas
end
local function valorDe(o)
	local ok, v = pcall(function() return o.GetValue and o.GetValue() end)
	if not ok then return "?" end
	if type(v) == "number" then return f1(v) end
	return tostring(v)
end
local function buscarOpcion(w, id)
	for _, o in ipairs(w._GlobalOptionRegistry) do if o.Id == id then return o end end
	local low = string.lower(id)
	for _, o in ipairs(w._GlobalOptionRegistry) do
		if string.lower(tostring(o.Id)) == low or string.lower(tostring(o.NameEnglish or "")) == low then return o end
	end
	return nil
end
local function ponerValor(o, v)
	if o.Kind == "Button" then
		if v == false then return "boton: no se toca" end
		if type(o.Fire) ~= "function" then return "boton sin Fire (Yin-UI viejo)" end
		o.Fire()
		return "boton tocado"
	end
	if type(o.SetValue) ~= "function" then return "sin SetValue" end
	o.SetValue(v)
	return "ahora = " .. valorDe(o)
end

-- medicion de movimiento (misma logica que mover)
local function hookJoy()
	if G.YXJoyCtl then return true end
	local ok, ctl = pcall(function() return require(P:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 2)):GetControls() end)
	if ok and type(ctl) == "table" and type(ctl.GetMoveVector) == "function" then
		G.YXJoyOrig = G.YXJoyOrig or ctl.GetMoveVector
		ctl.GetMoveVector = function(self, ...) if G.YXJoyVec then return G.YXJoyVec end return G.YXJoyOrig(self, ...) end
		G.YXJoyCtl = ctl
		return true
	end
	return false
end
local function root() local c = P.Character return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart), c and c:FindFirstChildOfClass("Humanoid") end
local function medir(pr)
	local r, h = root()
	if not r then return "sin personaje" end
	if G.YXSky and G.YXSky.volver then G.YXSky.volver() task.wait(0.4) end
	local seg = math.clamp(pr.segundos or 2, 0.2, 12)
	local dir = Vector3.new(math.clamp(pr.derecha or 0, -1, 1), 0, -math.clamp(pr.adelante or 1, -1, 1))
	if dir.Magnitude > 1 then dir = dir.Unit end
	local mv = nil
	if pr.saltar then pcall(function()
		local c = require(game:GetService("ReplicatedStorage").Services.Asset.CharacterService):GetLocalCharacter()
		if c and c.Movement and type(c.Movement.JumpReact) == "function" then mv = c.Movement end
	end) end
	local p0 = r.Position
	local maxV, sumV, n, saltos, enAire, ult = 0, 0, 0, 0, false, 0
	G.YXJoyVec = dir
	local conn = RS.Heartbeat:Connect(function()
		local rr, hh = root()
		if not rr then return end
		local v = rr.AssemblyLinearVelocity
		local hv = Vector3.new(v.X, 0, v.Z).Magnitude
		maxV = math.max(maxV, hv); sumV = sumV + hv; n = n + 1
		local aire = hh and hh.FloorMaterial == Enum.Material.Air
		if aire and not enAire then saltos = saltos + 1 end
		enAire = aire
		if pr.saltar and hh then
			if mv then
				if not aire and os.clock() - ult > 0.2 then ult = os.clock(); mv.JumpHeldDown = false; pcall(mv.JumpReact, mv) end
			else hh.Jump = true end
		end
	end)
	task.wait(seg)
	conn:Disconnect()
	if mv then mv.JumpHeldDown = false end
	G.YXJoyVec = nil
	local rr = root()
	local v = rr and rr.AssemblyLinearVelocity or Vector3.zero
	local dist = rr and (Vector3.new(rr.Position.X, 0, rr.Position.Z) - Vector3.new(p0.X, 0, p0.Z)).Magnitude or 0
	task.wait(0.3)
	return string.format("dist=%s  vmax=%s  vprom=%s  vfinal=%s  saltos/caidas=%d", f1(dist), f1(maxV), f1(n > 0 and sumV / n or 0), f1(Vector3.new(v.X, 0, v.Z).Magnitude), saltos)
end

-- ===================== herramientas =====================
local T = A.tipo

if T == "yin_opcion" then
	local w, nv = ventanaViva()
	if not w then return "No hay ventana de Yin Yang abierta (usa recargar_yin)." end
	if A.id and A.id ~= "" then
		local o = buscarOpcion(w, A.id)
		if not o then return "No existe la opcion " .. A.id .. " (usa buscar para ver los Id)." end
		if A.valor ~= nil then
			local ok, r = pcall(ponerValor, o, A.valor)
			return o.Id .. " [" .. tostring(o.Kind) .. "]: " .. (ok and r or ("error: " .. tostring(r)))
		end
		return o.Id .. " [" .. tostring(o.Kind) .. "] = " .. valorDe(o) .. "  (EN: " .. tostring(o.NameEnglish) .. ")"
	end
	local q = string.lower(A.buscar or "")
	local out, n = {}, 0
	for _, o in ipairs(w._GlobalOptionRegistry) do
		local key = string.lower(tostring(o.Id) .. " " .. tostring(o.NameEnglish or ""))
		if q == "" or string.find(key, q, 1, true) then
			n = n + 1
			if n <= (A.max or 40) then out[#out + 1] = o.Id .. " [" .. tostring(o.Kind) .. "] = " .. (o.Kind == "Button" and "-" or valorDe(o)) end
		end
	end
	table.insert(out, 1, n .. " opciones" .. (q ~= "" and (" con \"" .. q .. "\"") or "") .. " (ventanas abiertas: " .. nv .. ")")
	if n > (A.max or 40) then out[#out + 1] = "... y " .. (n - (A.max or 40)) .. " mas" end
	return table.concat(out, "\n")

elseif T == "recargar_yin" then
	local _, todas = ventanas()
	local cerradas = 0
	for _, t in ipairs(todas) do if pcall(function() t:Destroy() end) then cerradas = cerradas + 1 end end
	task.wait(0.5)
	local commit = (A.commit and A.commit ~= "") and A.commit or "main"
	-- opcional: forzar la version de Yin-UI (raw de GitHub cachea main unos minutos)
	if A.ui_commit and A.ui_commit ~= "" then
		G.YXUILoader = "https://raw.githubusercontent.com/YinScripts/Yin-UI/" .. A.ui_commit .. "/loader.lua"
		if not G.YXUIHook and hookmetamethod then
			local old
			old = hookmetamethod(game, "__namecall", function(self, ...)
				if getnamecallmethod() == "HttpGet" and self == game and G.YXUILoader then
					local a = { ... }
					if type(a[1]) == "string" and a[1]:find("Yin%-UI/refs/heads/main/loader.lua") then a[1] = G.YXUILoader return old(self, table.unpack(a)) end
				end
				return old(self, ...)
			end)
			G.YXUIHook = true
		end
	end
	local antes = {}
	for _, t in ipairs(todas) do antes[t] = true end
	local ok, src = pcall(function() return game:HttpGet("https://raw.githubusercontent.com/YinScripts/Yin-Game/" .. commit .. "/p/b1a17bf1787099f7.txt") end)
	if not ok then return "No pude bajar Yin Yang (" .. commit .. "): " .. tostring(src) end
	if commit ~= "main" then src = src:gsub("Yin%-Game/main/", "Yin-Game/" .. commit .. "/") end
	local f, err = loadstring(src)
	if not f then return "Error de sintaxis en el manifiesto: " .. tostring(err) end
	local t0 = os.clock()
	local errCarga = nil
	task.spawn(function() local ok2, e = pcall(f) if not ok2 then errCarga = tostring(e) end end)
	local nueva = nil
	while os.clock() - t0 < math.clamp(A.espera or 25, 5, 27) do
		task.wait(1)
		for _, t in ipairs(getgc(true)) do
			if type(t) == "table" and rawget(t, "_GlobalOptionRegistry") and not antes[t] and #t._GlobalOptionRegistry > 50 then nueva = t end
		end
		if nueva or errCarga then break end
	end
	if errCarga then return "Fallo al cargar: " .. errCarga end
	if not nueva then return "Cerre " .. cerradas .. " ventana(s); la nueva no aparecio en " .. f1(os.clock() - t0) .. " s (puede seguir cargando: proba yin_opcion en un rato)." end
	task.wait(1)
	return "Yin Yang " .. commit .. " cargado en " .. f1(os.clock() - t0) .. " s · " .. #nueva._GlobalOptionRegistry .. " opciones · cerre " .. cerradas .. " ventana(s) vieja(s)" .. (A.ui_commit and (" · Yin-UI " .. A.ui_commit) or "")

elseif T == "comparar" then
	if not hookJoy() then return "No pude tomar el joystick (sin ControlModule)." end
	local w = ventanaViva()
	if not w then return "No hay ventana de Yin Yang abierta." end
	local o = buscarOpcion(w, A.id or "")
	if not o then return "No existe la opcion " .. tostring(A.id) end
	local original = nil
	pcall(function() original = o.GetValue() end)
	local valores = A.valores or { false, true }
	local pr = A.prueba or {}
	local out = { "Prueba: adelante=" .. tostring(pr.adelante or 1) .. " derecha=" .. tostring(pr.derecha or 0) .. " " .. tostring(pr.segundos or 2) .. "s" .. (pr.saltar and " saltando" or "") .. (G.YXSky and " · desde el centro de la plataforma" or " · sin plataforma: arranca donde este") }
	for _, v in ipairs(valores) do
		pcall(ponerValor, o, v)
		task.wait(0.4)
		out[#out + 1] = o.Id .. " = " .. tostring(v) .. "  ->  " .. medir(pr)
	end
	if original ~= nil then pcall(ponerValor, o, original) end
	out[#out + 1] = "(quedo como estaba: " .. tostring(original) .. ")"
	return table.concat(out, "\n")

elseif T == "buscar_codigo" then
	local q = A.texto or ""
	if q == "" then return "Falta texto." end
	local maxR = math.clamp(A.max or 30, 1, 80)
	local ctx = math.clamp(A.contexto or 0, 0, 3)
	local fuentes = {}
	G.YXSrc = G.YXSrc or {}
	if A.fuente == "yinyang" or A.fuente == "yinui" then
		local key = A.fuente .. ":" .. (A.commit or "main")
		local cache = G.YXSrc[key]
		if not cache then
			cache = {}
			if A.fuente == "yinyang" then
				local base = "https://raw.githubusercontent.com/YinScripts/Yin-Game/" .. (A.commit or "main") .. "/"
				local man = game:HttpGet(base .. "p/b1a17bf1787099f7.txt")
				for path in man:gmatch('"(p/[0-9a-f]+%.txt)"') do cache[#cache + 1] = { nombre = path, url = base .. path } end
			else
				local loader = game:HttpGet("https://raw.githubusercontent.com/YinScripts/Yin-UI/" .. (A.commit or "main") .. "/loader.lua")
				local base = loader:match('local base = "([^"]+)"')
				local total = tonumber(loader:match("local total, workers = (%d+)")) or 0
				for i = 1, total do
					local nm = string.format("%03d.txt", i)
					cache[#cache + 1] = { nombre = nm, url = base .. nm }
				end
			end
			-- bajar en paralelo (8 a la vez)
			local pend, idx = 0, 0
			local function sig()
				idx = idx + 1
				local it = cache[idx]
				if not it then return end
				pend = pend + 1
				task.spawn(function()
					local ok, s = pcall(function() return game:HttpGet(it.url) end)
					it.src = ok and s or ""
					pend = pend - 1
					sig()
				end)
			end
			for _ = 1, 8 do sig() end
			local t0 = os.clock()
			while (pend > 0 or idx <= #cache) and os.clock() - t0 < 25 do task.wait(0.05) end
			for _, it in ipairs(cache) do it.src = it.src or "" end
			G.YXSrc[key] = cache
		end
		fuentes = cache
	else
		-- scripts del juego: decompile (con cache). ruta filtra por GetFullName
		local filtro = string.lower(A.ruta or "")
		local lista = {}
		local vistos = {}
		for _, fn in ipairs({ getloadedmodules, getscripts }) do
			if fn then for _, s in ipairs(fn() or {}) do
				if not vistos[s] then vistos[s] = true
					local ok, full = pcall(function() return s:GetFullName() end)
					if ok and (filtro == "" or string.find(string.lower(full), filtro, 1, true)) and not full:find("CoreGui") and not full:find("CorePackages") then lista[#lista + 1] = { s = s, full = full } end
				end
			end end
		end
		table.sort(lista, function(x, y) return #x.full < #y.full end) -- primero las rutas mas cortas (las mas cercanas a ruta)
		local limite = math.clamp(A.max_scripts or 40, 1, 200)
		local t0 = os.clock()
		for i, it in ipairs(lista) do
			if i > limite or os.clock() - t0 > 22 then fuentes.cortado = true break end
			local src = G.YXSrc[it.s]
			if not src then
				local done, res = false, nil
				task.spawn(function() res = { pcall(decompile, it.s) } done = true end)
				local t1 = os.clock()
				while not done and os.clock() - t1 < 6 do task.wait() end
				if done and res[1] and type(res[2]) == "string" and not res[2]:find("__YY_PROTECTED__", 1, true) then src = res[2]
				else
					src = ""
					fuentes.fallos = (fuentes.fallos or 0) + 1
					fuentes.error = fuentes.error or (not done and "tardo mas de 6 s" or tostring(res[2]):sub(1, 120))
				end
				if src ~= "" then G.YXSrc[it.s] = src end
			end
			fuentes[#fuentes + 1] = { nombre = it.full, src = src }
		end
		fuentes.total = #lista
	end
	local out, n = {}, 0
	local ql = string.lower(q)
	for _, fte in ipairs(fuentes) do
		local lines = {}
		for l in (fte.src .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = l end
		for i, l in ipairs(lines) do
			if string.find(string.lower(l), ql, 1, true) then
				n = n + 1
				if n <= maxR then
					if ctx > 0 then
						out[#out + 1] = "== " .. fte.nombre .. ":" .. i
						for j = math.max(1, i - ctx), math.min(#lines, i + ctx) do out[#out + 1] = (j == i and "> " or "  ") .. j .. "  " .. lines[j]:sub(1, 200) end
					else
						out[#out + 1] = fte.nombre .. ":" .. i .. "  " .. l:gsub("^%s+", ""):sub(1, 200)
					end
				end
			end
		end
	end
	local head = n .. " coincidencias de \"" .. q .. "\" en " .. #fuentes .. " archivo(s)"
	if fuentes.total then head = head .. " (de " .. fuentes.total .. " scripts" .. (fuentes.cortado and ", cortado por limite o tiempo: usa ruta o max_scripts" or "") .. ")" end
	if fuentes.fallos then head = head .. "\nOJO: " .. fuentes.fallos .. " no se pudieron descompilar (" .. tostring(fuentes.error) .. "). Si dice __YY_PROTECTED__, Yin Yang esta bloqueando decompile: cerralo y volve a buscar." end
	if n > maxR then out[#out + 1] = "... y " .. (n - maxR) .. " mas" end
	return head .. "\n" .. table.concat(out, "\n")

elseif T == "esperar" then
	local presets = {
		personaje = "local c = game.Players.LocalPlayer.Character return c and c:FindFirstChildOfClass('Humanoid') and c.PrimaryPart and true",
		vivo = "local c = game.Players.LocalPlayer.Character local h = c and c:FindFirstChildOfClass('Humanoid') return h and h.Health > 0",
		quieto = "local c = game.Players.LocalPlayer.Character local r = c and c.PrimaryPart return r and r.AssemblyLinearVelocity.Magnitude < 1",
	}
	local code = presets[A.que or ""] or A.condicion
	if not code or code == "" then return "Pasa que (personaje, vivo, quieto) o condicion (codigo Luau que devuelve true)." end
	if not code:find("return") then code = "return " .. code end
	local f, err = loadstring(code)
	if not f then return "Error en la condicion: " .. tostring(err) end
	local t0 = os.clock()
	local lim = math.clamp(A.max or 25, 1, 28)
	while os.clock() - t0 < lim do
		local ok, v = pcall(f)
		if ok and v then return "Listo en " .. f1(os.clock() - t0) .. " s (valor: " .. tostring(v) .. ")" end
		task.wait(0.25)
	end
	local ok, v = pcall(f)
	return "No paso en " .. lim .. " s (ultimo valor: " .. (ok and tostring(v) or ("error " .. tostring(v))) .. ")"

elseif T == "errores" then
	local LS = game:GetService("LogService")
	if not G.YXErr then
		G.YXErr = { lista = {}, n = 0, visto = 0 }
		local E = G.YXErr
		local function add(msg, tipo)
			if tipo ~= Enum.MessageType.MessageError and tipo ~= Enum.MessageType.MessageWarning then return end
			E.n = E.n + 1
			E.lista[#E.lista + 1] = { i = E.n, m = tostring(msg), e = tipo == Enum.MessageType.MessageError }
			if #E.lista > 400 then table.remove(E.lista, 1) end
		end
		pcall(function() for _, h in ipairs(LS:GetLogHistory()) do add(h.message, h.messageType) end end)
		E.conn = LS.MessageOut:Connect(add)
	end
	local E = G.YXErr
	local filtro = string.lower(A.filtro or "")
	local agrup, orden = {}, {}
	local desde = A.todos and 0 or E.visto
	for _, it in ipairs(E.lista) do
		if it.i > desde and (A.advertencias or it.e) and (filtro == "" or string.find(string.lower(it.m), filtro, 1, true)) then
			local k = it.m:sub(1, 300)
			if not agrup[k] then agrup[k] = { c = 0, e = it.e } orden[#orden + 1] = k end
			agrup[k].c = agrup[k].c + 1
		end
	end
	E.visto = E.n
	if #orden == 0 then return "Sin errores nuevos" .. (filtro ~= "" and (" con \"" .. filtro .. "\"") or "") .. "." end
	local out = {}
	for i, k in ipairs(orden) do
		if i > (A.max or 25) then out[#out + 1] = "... y " .. (#orden - i + 1) .. " distintos mas" break end
		out[#out + 1] = (agrup[k].e and "[error] " or "[aviso] ") .. (agrup[k].c > 1 and ("x" .. agrup[k].c .. " ") or "") .. k
	end
	return table.concat(out, "\n")

elseif T == "reentrar" then
	local TS = game:GetService("TeleportService")
	if A.anti_afk ~= false and queue_on_teleport then
		pcall(queue_on_teleport, "pcall(function() for _, c in ipairs(getconnections(game:GetService('Players').LocalPlayer.Idled)) do c:Disable() end end)")
	end
	task.delay(1.5, function()
		if A.servidor == "otro" then TS:Teleport(game.PlaceId, P)
		else TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, P) end
	end)
	return "Reentrando (" .. (A.servidor == "otro" and "otro servidor" or "mismo servidor") .. ") en 1.5 s. YinExec se va a desconectar: espera unos 20-40 s y usa estado. Si no vuelve solo, el jugador tiene que ejecutar YinExec otra vez."
end
return "tipo desconocido: " .. tostring(T)
