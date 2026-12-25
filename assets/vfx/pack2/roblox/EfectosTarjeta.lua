-- EfectosTarjeta (25/12): dibuja en 2D los efectos (ParticleEmitter, Beam y BillboardGui) en las tarjetas con maniqui 3D, porque Roblox no
-- dibuja particulas dentro de un ViewportFrame. Lee los emisores reales, asi sirve para cualquier aura o emote sin configurar nada.
-- EM.fx2d(vp, modelo, cam, aura): vp = ViewportFrame ya armado; aura = id de RunNextAurasPlantillas (opcional, la pone en el maniqui).
-- EM.tarjetaAura(padre, id, z): maniqui + aura + efectos. Devuelve el ViewportFrame.
return function(T)
	local EM = T.EM
	local RS = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local TOPE, POR_CUADRO = 54, 5 -- sprites por tarjeta; tarjetas que se actualizan en cada cuadro
	local LADO = 1024 -- las hojas de sprites son de 1024 x 1024
	local DESTINOS = {HRP = {"HumanoidRootPart"}, PieI = {"Left Leg"}, PieD = {"Right Leg"}}
	local GRILLA = {[Enum.ParticleFlipbookLayout.Grid2x2] = 2, [Enum.ParticleFlipbookLayout.Grid4x4] = 4, [Enum.ParticleFlipbookLayout.Grid8x8] = 8}
	local vivas, turno = {}, 0

	local function azar(a, b)
		local x = math.sin(a * 12.9898 + b * 78.233 + 1.7) * 43758.5453
		return x - math.floor(x)
	end
	local function curva(seq) -- NumberSequence -> funcion
		local k = seq.Keypoints
		return function(u)
			for i = 2, #k do
				if u <= k[i].Time then
					local a, b = k[i - 1], k[i]
					return a.Value + (b.Value - a.Value) * (u - a.Time) / math.max(b.Time - a.Time, 1e-4)
				end
			end
			return k[#k].Value
		end
	end
	local function color(seq, brillo)
		local k = seq.Keypoints
		local claro = math.clamp((brillo - 1) / 12, 0, 0.45)
		return function(u)
			for i = 2, #k do
				if u <= k[i].Time then
					local a, b = k[i - 1], k[i]
					return a.Value:Lerp(b.Value, (u - a.Time) / math.max(b.Time - a.Time, 1e-4)):Lerp(Color3.new(1, 1, 1), claro)
				end
			end
			return k[#k].Value
		end
	end
	local function imagen(capa, tex)
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency, im.BorderSizePixel, im.Active = 1, 0, false
		im.AnchorPoint = Vector2.new(0.5, 0.5)
		im.Image, im.ZIndex, im.Visible = tex, capa.ZIndex, false
		im.Parent = capa
		return im
	end

	local function emisor(e, cap)
		local g = GRILLA[e.FlipbookLayout]
		local vida = e.Lifetime
		local n = math.clamp(math.ceil(e.Rate * vida.Max), 1, cap)
		local plano = e.Orientation == Enum.ParticleOrientation.VelocityPerpendicular
		return {
			e = e, n = n, ritmo = math.min(e.Rate, n / vida.Max), g = g, modo = e.FlipbookMode, fps = e.FlipbookFramerate, alAzar = e.FlipbookStartRandom,
			vida = vida, vel = e.Speed, abre = e.SpreadAngle, dir = Vector3.FromNormalId(e.EmissionDirection), acel = e.Acceleration, freno = e.Drag,
			rot = e.Rotation, gira = e.RotSpeed, tam = curva(e.Size), tr = curva(e.Transparency), col = color(e.Color, e.Brightness), z = e.ZOffset, plano = plano,
			borde = e.ShapeStyle == Enum.ParticleEmitterShapeStyle.Surface, ims = {},
		}
	end

	-- donde esta el emisor: CFrame y tamano del volumen. Las auras que giran se mueven aca igual que en AurasAnimador.
	local function lugar(o, t)
		if o:IsA("BasePart") then return o.CFrame, o.Size end
		local base = o.Parent.CFrame
		local fase = o:GetAttribute("AuraOrbitaFase")
		if fase then
			local r, a = o:GetAttribute("AuraOrbitaRadio") or 2.35, t * 0.72 + fase
			return base * CFrame.new(math.cos(a) * r, 0.5 + 0.3 * math.sin(t * 1.2 + fase), math.sin(a) * r), nil
		end
		local bala = o:GetAttribute("Orbita")
		if bala then
			local a = t * 3.2 - (bala == "B" and 0.32 or 0)
			return base * CFrame.new(math.cos(a) * 1.7, 1, math.sin(a) * 1.7), nil
		end
		return base * o.CFrame, nil
	end

	local function pintar(v, t)
		local tam = v.detras.AbsoluteSize
		if tam.X < 4 or tam.Y < 4 then return end
		local cam = v.cam
		local foco = tam.Y / 2 / math.tan(math.rad(cam.FieldOfView) / 2)
		local cf = cam.CFrame
		local function punto(p) -- mundo -> pixeles, escala y distancia
			local q = cf:PointToObjectSpace(p)
			local d = math.max(-q.Z, 0.1)
			return tam.X / 2 + q.X / d * foco, tam.Y / 2 - q.Y / d * foco, foco / d, d
		end
		local _, _, _, centro = punto(v.centro)
		for i, E in ipairs(v.emisores) do
			local base, caja = lugar(E.e.Parent, t)
			for s = 1, E.n do
				local vuelta = math.floor((t * E.ritmo - s) / E.n)
				local id = s + vuelta * E.n
				local edad = t - id / E.ritmo
				local vida = E.vida.Min + (E.vida.Max - E.vida.Min) * azar(id, i)
				local im = E.ims[s]
				if edad < 0 or edad >= vida then
					if im then im.Visible = false end
				else
					local u = edad / vida
					local p = Vector3.zero
					if caja then
						p = Vector3.new(azar(id, i + 1) - 0.5, azar(id, i + 2) - 0.5, azar(id, i + 3) - 0.5)
						if E.borde then p = p / math.max(math.abs(p.X), math.abs(p.Y), math.abs(p.Z), 0.01) * 0.5 end
						p = p * caja
					end
					local ax, ay = math.rad(E.abre.X) * (azar(id, i + 4) * 2 - 1), math.rad(E.abre.Y) * (azar(id, i + 5) * 2 - 1)
					local lado = math.abs(E.dir.Y) > 0.5 and Vector3.xAxis or Vector3.yAxis
					local dir = CFrame.fromAxisAngle(lado, ax) * CFrame.fromAxisAngle(E.dir:Cross(lado), ay) * E.dir
					local vel = E.vel.Min + (E.vel.Max - E.vel.Min) * azar(id, i + 6)
					local avance = E.freno > 0 and (1 - math.exp(-0.693 * E.freno * edad)) / (0.693 * E.freno) or edad
					local mundo = base * p + base:VectorToWorldSpace(dir) * vel * avance + E.acel * (0.5 * edad * edad)
					local x, y, esc, d = punto(mundo)
					local px = E.tam(u) * 2 * esc -- en Roblox Size 1 mide 2 studs
					local tr = E.tr(u)
					if not im then
						local atras
						if E.plano then atras = math.abs(base:VectorToWorldSpace(E.dir).Y) > 0.5 or d > centro
						elseif caja then atras = s % 2 == 0 and E.z <= 0
						else atras = d - E.z > centro + 0.3 end
						im = imagen(atras and v.detras or v.delante, E.e.Texture)
						if E.g then im.ImageRectSize = Vector2.new(LADO / E.g, LADO / E.g) end
						E.ims[s] = im
					end
					im.Visible = tr < 0.99 and px > 0.5
					if im.Visible then
						local w, h = px, px
						local giro = E.rot.Min + (E.rot.Max - E.rot.Min) * azar(id, i + 7) + (E.gira.Min + (E.gira.Max - E.gira.Min) * azar(id, i + 8)) * edad
						if E.plano then
							local normal = base:VectorToWorldSpace(E.dir)
							local k = math.max(math.abs(normal:Dot((mundo - cf.Position).Unit)), 0.06)
							if math.abs(normal.Y) > 0.5 then h, giro = px * k, 0 else w, giro = px * k, k > 0.85 and giro or 0 end
						end
						im.Position, im.Size, im.Rotation = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), giro
						im.ImageTransparency, im.ImageColor3 = tr, E.col(u)
						if E.g then
							local total, c = E.g * E.g, 0
							if E.modo == Enum.ParticleFlipbookMode.OneShot then c = math.min(math.floor(u * total), total - 1)
							elseif E.modo == Enum.ParticleFlipbookMode.Random then c = math.floor(azar(id, i + 9) * total)
							else c = math.floor((E.alAzar and azar(id, i + 9) * total or 0) + edad * E.fps.Max) % total end
							im.ImageRectOffset = Vector2.new(c % E.g, math.floor(c / E.g)) * (LADO / E.g)
						end
					end
				end
			end
		end
		for _, B in ipairs(v.haces) do
			local b = B.b
			if b.Attachment0 and b.Attachment1 then
				local x0, y0, e0 = punto(lugar(b.Attachment0, t).Position)
				local x1, y1, e1 = punto(lugar(b.Attachment1, t).Position)
				local im = B.im
				im.Visible = true
				im.Position = UDim2.fromOffset((x0 + x1) / 2, (y0 + y1) / 2)
				im.Size = UDim2.fromOffset(math.max(math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2), 1), math.max((b.Width0 * e0 + b.Width1 * e1) / 2, 1))
				im.Rotation = math.deg(math.atan2(y1 - y0, x1 - x0))
			end
		end
		for _, B in ipairs(v.carteles) do
			local x, y, esc = punto(lugar(B.g.Parent, t).Position)
			B.im.Visible = true
			B.im.Position, B.im.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(B.g.Size.X.Scale * esc, B.g.Size.Y.Scale * esc)
		end
	end

	local function seVe(v) -- todo lo de arriba visible y la tarjeta dentro de la pantalla
		local f = v.detras
		local a, b = f.AbsolutePosition, f.AbsolutePosition + f.AbsoluteSize
		local p = f.Parent
		while p do
			if p:IsA("GuiObject") then
				if not p.Visible then return false end
				if p.ClipsDescendants then
					local c = p.AbsolutePosition
					local d = c + p.AbsoluteSize
					if b.X < c.X or b.Y < c.Y or a.X > d.X or a.Y > d.Y then return false end
				end
			elseif p:IsA("ScreenGui") then
				return p.Enabled
			end
			p = p.Parent
		end
		return false
	end

	RunService.RenderStepped:Connect(function()
		local total = #vivas
		if total == 0 then return end
		local hechas = 0
		for _ = 1, total do
			turno = turno % math.max(#vivas, 1) + 1
			local v = vivas[turno]
			if not v then return end
			if not v.detras:IsDescendantOf(game) then
				table.remove(vivas, turno)
				turno = turno - 1
			elseif seVe(v) then
				local ok, err = pcall(pintar, v, tick() - v.inicio)
				if not ok then warn("[EfectosTarjeta] " .. tostring(err)) table.remove(vivas, turno) turno = turno - 1 end
				hechas = hechas + 1
				if hechas >= POR_CUADRO then return end
			end
		end
	end)

	-- pone el aura en el maniqui igual que el servidor en el personaje
	local function ponerAura(modelo, id)
		local carpeta = RS:FindFirstChild("RunNextAurasPlantillas")
		local plantilla = carpeta and carpeta:FindFirstChild(id)
		local cabeza = modelo:FindFirstChild("Head")
		if not plantilla or not cabeza then return end
		local puntos = {}
		for _, o in ipairs(plantilla:GetChildren()) do
			local base = cabeza
			for _, n in ipairs(DESTINOS[o:GetAttribute("Destino")] or {}) do base = modelo:FindFirstChild(n) or base end
			local c = o:Clone()
			c.Parent = base
			if c:IsA("BasePart") then
				c.Anchored = true
				local off = c:GetAttribute("Offset")
				c.CFrame = base.CFrame * (typeof(off) == "CFrame" and off or CFrame.new())
			elseif c:IsA("Attachment") then
				puntos[c.Name] = c
			end
		end
		for _, a in pairs(puntos) do
			for _, e in ipairs(a:GetDescendants()) do
				if e:IsA("Beam") and e:GetAttribute("A0") then e.Attachment0, e.Attachment1 = puntos[e:GetAttribute("A0")], puntos[e:GetAttribute("A1") or ""] end
			end
		end
	end

	function EM.fx2d(vp, modelo, cam, aura)
		if aura then ponerAura(modelo, aura) end
		local z = vp.ZIndex
		vp.ZIndex = z + 1
		local function capa(nombre, zi)
			local f = Instance.new("Frame")
			f.Name, f.BackgroundTransparency, f.BorderSizePixel, f.Active, f.ClipsDescendants, f.ZIndex = nombre, 1, 0, false, true, zi
			f.AnchorPoint, f.Position, f.Size = vp.AnchorPoint, vp.Position, vp.Size
			f.Parent = vp.Parent
			return f
		end
		local torso = modelo:FindFirstChild("Torso")
		local v = {detras = capa("FxDetras", z), delante = capa("FxDelante", z + 2), cam = cam, centro = torso and torso.Position or Vector3.zero,
			inicio = tick() - 20, emisores = {}, haces = {}, carteles = {}}
		local lista, suma = {}, 0
		for _, e in ipairs(modelo:GetDescendants()) do
			if e:IsA("ParticleEmitter") and e.Rate > 0 then
				lista[#lista + 1] = e
				suma = suma + math.ceil(e.Rate * e.Lifetime.Max)
			elseif e:IsA("Beam") then
				local im = imagen(v.detras, e.Texture)
				im.ImageColor3, im.ImageTransparency = e.Color.Keypoints[1].Value, 0.15
				v.haces[#v.haces + 1] = {b = e, im = im}
			elseif e:IsA("BillboardGui") and e:FindFirstChild("Imagen") then
				local o = e.Imagen
				local im = imagen(e.Parent.Position.Z > 0.5 and v.detras or v.delante, o.Image)
				im.ImageColor3, im.ImageTransparency = o.ImageColor3, o.ImageTransparency
				v.carteles[#v.carteles + 1] = {g = e, im = im}
			end
		end
		for _, e in ipairs(lista) do
			local parte = math.ceil(e.Rate * e.Lifetime.Max)
			v.emisores[#v.emisores + 1] = emisor(e, math.max(1, suma > TOPE and math.floor(parte * TOPE / suma) or parte))
		end
		if #v.emisores + #v.haces + #v.carteles == 0 then v.detras:Destroy() v.delante:Destroy() return end
		-- el ViewportFrame no dibuja los emisores: se apagan para que no gasten
		for _, e in ipairs(lista) do e.Enabled = false end
		vivas[#vivas + 1] = v
		vp.Destroying:Connect(function() v.detras:Destroy() v.delante:Destroy() end)
		return v
	end

	local MIRA = Vector3.new(4.25, 1.7, -8.5).Unit -- la camara de las tarjetas de Evade
	function EM.tarjetaAura(padre, id, z)
		local modelo = T.miniAuraBase()
		local vp = Instance.new("ViewportFrame")
		vp.Name, vp.Size, vp.BackgroundTransparency, vp.BorderSizePixel, vp.Active, vp.ZIndex = "Personaje", UDim2.new(1, 0, 1, 0), 1, 0, false, z
		vp.Ambient, vp.LightColor, vp.LightDirection = Color3.fromRGB(170, 170, 180), Color3.new(1, 1, 1), Vector3.new(-0.4, -1, -0.6)
		modelo.Parent = vp
		local cam = Instance.new("Camera")
		cam.FieldOfView = 30
		local foco = (modelo:FindFirstChild("Torso") and modelo.Torso.Position or Vector3.zero) + Vector3.new(0, -0.35, 0)
		cam.CFrame = CFrame.lookAt(foco + MIRA * 13.5, foco)
		cam.Parent = vp
		vp.CurrentCamera = cam
		vp.Parent = padre
		EM.fx2d(vp, modelo, cam, id)
		return vp
	end
end
