-- YinExec captura: junta la interfaz visible y un render del 3D por rayos y lo deja en getgenv().__YXCAP (JSON)
local P = __PARAMS__
local HS = game:GetService("HttpService")
local GS = game:GetService("GuiService")
local cam = workspace.CurrentCamera
local vp = cam.ViewportSize
local inset = GS:GetGuiInset()
local out = { w = math.floor(vp.X), h = math.floor(vp.Y), els = {}, juego = "", t = os.clock() }
pcall(function() out.juego = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
local function hex(c) return string.format("%02x%02x%02x", math.floor(c.R * 255 + .5), math.floor(c.G * 255 + .5), math.floor(c.B * 255 + .5)) end
local function r1(n) return math.floor(n * 10 + .5) / 10 end

-- ===== interfaz =====
if P.ui then
	local roots = {}
	local pg = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local function addRoot(g, src)
		if g:IsA("LayerCollector") and g:IsA("ScreenGui") and g.Enabled then
			if not P.yinexec and (g.Name == "YinExec") then return end
			roots[#roots + 1] = { g = g, src = src }
		end
	end
	if pg then for _, g in ipairs(pg:GetChildren()) do addRoot(g, "PlayerGui") end end
	pcall(function() if gethui then for _, g in ipairs(gethui():GetChildren()) do addRoot(g, "hui") end end end)
	if P.core then pcall(function() for _, g in ipairs(game:GetService("CoreGui"):GetChildren()) do addRoot(g, "CoreGui") end end) end
	table.sort(roots, function(a, b) return a.g.DisplayOrder < b.g.DisplayOrder end)
	local n = 0
	local function cornerPx(o, w, h)
		local c = o:FindFirstChildOfClass("UICorner")
		if not c then return 0 end
		local r = c.CornerRadius.Scale * math.min(w, h) + c.CornerRadius.Offset
		return math.max(0, math.min(r, math.min(w, h) / 2))
	end
	local function walk(o, clip, global, depth)
		if n >= P.max then return end
		local kids = o:GetChildren()
		local list = {}
		for i, k in ipairs(kids) do if k:IsA("GuiObject") and k.Visible then list[#list + 1] = { k = k, i = i } end end
		if not global then table.sort(list, function(a, b) if a.k.ZIndex ~= b.k.ZIndex then return a.k.ZIndex < b.k.ZIndex end return a.i < b.i end) end
		for _, it in ipairs(list) do
			local k = it.k
			local ap, as = k.AbsolutePosition, k.AbsoluteSize
			local x, y, w, h = ap.X + inset.X, ap.Y + inset.Y, as.X, as.Y
			-- fuera de pantalla o del recorte: se salta este (y sus hijos si recorta)
			local cx1, cy1, cx2, cy2 = clip[1], clip[2], clip[3], clip[4]
			local vis = x < cx2 and y < cy2 and x + w > cx1 and y + h > cy1 and w > 0 and h > 0
			if vis then
				n = n + 1
				local e = { x = r1(x), y = r1(y), w = r1(w), h = r1(h), c = { r1(cx1), r1(cy1), r1(cx2), r1(cy2) }, z = global and k.ZIndex or nil }
				local rot = k.Rotation
				if rot ~= 0 then e.rot = r1(rot) end
				if k.BackgroundTransparency < 1 then e.bg = hex(k.BackgroundColor3); e.bt = r1(k.BackgroundTransparency) end
				local cr = cornerPx(k, w, h)
				if cr > 0 then e.cr = r1(cr) end
				local st = k:FindFirstChildOfClass("UIStroke")
				if st and st.Enabled and st.Transparency < 1 and st.Thickness > 0 then
					e.st = { hex(st.Color), r1(st.Transparency), r1(st.Thickness), st.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual and (k:IsA("TextLabel") or k:IsA("TextButton") or k:IsA("TextBox")) and 1 or 0 }
				end
				local gr = k:FindFirstChildOfClass("UIGradient")
				if gr and gr.Enabled then
					local ks = gr.Color.Keypoints
					local ts = gr.Transparency.Keypoints
					e.gr = { hex(ks[1].Value), hex(ks[#ks].Value), r1(gr.Rotation), r1(ts[1].Value), r1(ts[#ts].Value) }
				end
				if k:IsA("TextLabel") or k:IsA("TextButton") or k:IsA("TextBox") then
					local txt = k.Text
					if k:IsA("TextBox") and txt == "" then txt = k.PlaceholderText; e.ph = 1 end
					pcall(function() if k.RichText then txt = k.ContentText end end)
					if txt ~= "" and k.TextTransparency < 1 then
						e.tx = txt:sub(1, 400)
						e.tc = hex(e.ph and k.PlaceholderColor3 or k.TextColor3)
						e.tt = r1(k.TextTransparency)
						e.ts = k.TextScaled and 0 or k.TextSize
						e.tb = { r1(k.TextBounds.X), r1(k.TextBounds.Y) }
						e.ax = k.TextXAlignment.Name:sub(1, 1)
						e.ay = k.TextYAlignment.Name:sub(1, 1)
						e.wr = k.TextWrapped and 1 or 0
						local f = k.FontFace
						e.b = (f and f.Weight.Value >= 600) and 1 or 0
						local ts2 = k:FindFirstChildOfClass("UIStroke")
						if ts2 and ts2.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual and ts2.Enabled and ts2.Transparency < 1 then
							e.ost = { hex(ts2.Color), r1(ts2.Transparency), r1(ts2.Thickness) }
						end
					end
				end
				if k:IsA("ImageLabel") or k:IsA("ImageButton") then
					local img = k.Image
					if img ~= "" and k.ImageTransparency < 1 then
						e.im = img
						e.ic = hex(k.ImageColor3)
						e.it = r1(k.ImageTransparency)
						local rs = k.ImageRectSize
						if rs.X > 0 then e.rect = { k.ImageRectOffset.X, k.ImageRectOffset.Y, rs.X, rs.Y } end
						if P.cargadas then pcall(function() e.ok = k.IsLoaded and 1 or 0 end) end
					end
				end
				if k:IsA("ViewportFrame") then e.vf = 1 end
				if P.nombres then e.nm = k.Name end
				out.els[#out.els + 1] = e
			end
			local childClip = clip
			if k.ClipsDescendants or k:IsA("ScrollingFrame") then
				childClip = { math.max(cx1, x), math.max(cy1, y), math.min(cx2, x + w), math.min(cy2, y + h) }
			end
			if (vis or not k.ClipsDescendants) and depth < 60 then walk(k, childClip, global, depth + 1) end
			if n >= P.max then return end
		end
	end
	for _, r in ipairs(roots) do
		local g = r.g
		local global = g.ZIndexBehavior == Enum.ZIndexBehavior.Global
		local start = #out.els + 1
		walk(g, { 0, 0, vp.X, vp.Y }, global, 0)
		if global then
			-- Global: se ordena por ZIndex dentro de este ScreenGui, manteniendo el orden del árbol en empates
			local part = {}
			for i = start, #out.els do part[#part + 1] = { e = out.els[i], i = i } end
			table.sort(part, function(a, b) local za, zb = a.e.z or 1, b.e.z or 1 if za ~= zb then return za < zb end return a.i < b.i end)
			for j, p in ipairs(part) do out.els[start + j - 1] = p.e end
		end
	end
	out.trunc = n >= P.max and 1 or nil
end

-- ===== 3D por rayos =====
if P.mapa then
	local W, H = P.rw, math.max(1, math.floor(P.rw * vp.Y / vp.X + .5))
	local A = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ-_"
	local enc = {}
	for i = 0, 63 do enc[i] = A:sub(i + 1, i + 1) end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = false
	local ignore = {}
	local sun = game:GetService("Lighting"):GetSunDirection()
	if sun.Y < 0.1 then sun = Vector3.new(0.4, 0.8, 0.3).Unit end
	local sky = Color3.fromRGB(150, 190, 235)
	local fogEnd = math.min(game:GetService("Lighting").FogEnd, P.dist)
	local MAT = {
		[Enum.Material.Grass] = Color3.fromRGB(106, 127, 63), [Enum.Material.Sand] = Color3.fromRGB(205, 185, 140),
		[Enum.Material.Rock] = Color3.fromRGB(105, 105, 105), [Enum.Material.Snow] = Color3.fromRGB(235, 240, 245),
		[Enum.Material.Ground] = Color3.fromRGB(110, 90, 65), [Enum.Material.Mud] = Color3.fromRGB(80, 65, 50),
		[Enum.Material.Water] = Color3.fromRGB(60, 110, 160), [Enum.Material.Ice] = Color3.fromRGB(170, 210, 235),
		[Enum.Material.Asphalt] = Color3.fromRGB(70, 70, 72), [Enum.Material.Concrete] = Color3.fromRGB(125, 125, 120),
		[Enum.Material.LeafyGrass] = Color3.fromRGB(90, 120, 50), [Enum.Material.Basalt] = Color3.fromRGB(55, 55, 60),
		[Enum.Material.Slate] = Color3.fromRGB(85, 90, 95), [Enum.Material.Brick] = Color3.fromRGB(140, 80, 60),
		[Enum.Material.WoodPlanks] = Color3.fromRGB(140, 100, 60), [Enum.Material.Glacier] = Color3.fromRGB(150, 200, 230),
	}
	local px = table.create(W * H)
	local t0 = os.clock()
	for j = 0, H - 1 do
		for i = 0, W - 1 do
			local ray = cam:ViewportPointToRay((i + .5) * vp.X / W, (j + .5) * vp.Y / H)
			local origin, dir = ray.Origin, ray.Direction * P.dist
			local col = sky
			local hit = nil
			for _ = 1, 4 do
				hit = workspace:Raycast(origin, dir, params)
				if not hit then break end
				local inst = hit.Instance
				if inst:IsA("BasePart") and inst.Transparency > 0.85 then
					ignore[#ignore + 1] = inst
					params.FilterDescendantsInstances = ignore
				else break end
			end
			if hit then
				local inst = hit.Instance
				local base
				if inst:IsA("Terrain") then base = MAT[hit.Material] or Color3.fromRGB(100, 110, 90)
				else base = inst.Color end
				local lam = math.max(0, hit.Normal:Dot(sun))
				local k = 0.45 + 0.55 * lam
				local c = Color3.new(math.min(1, base.R * k), math.min(1, base.G * k), math.min(1, base.B * k))
				local d = (hit.Position - origin).Magnitude
				local f = math.clamp(d / fogEnd, 0, 1) ^ 1.5
				col = c:Lerp(sky, f * 0.85)
			end
			local r = math.floor(col.R * 15 + .5)
			local g = math.floor(col.G * 15 + .5)
			local b = math.floor(col.B * 15 + .5)
			local v = r * 256 + g * 16 + b
			px[j * W + i + 1] = enc[math.floor(v / 64)] .. enc[v % 64]
		end
		if os.clock() - t0 > 0.012 then task.wait(); t0 = os.clock() end
	end
	out.mapa = { w = W, h = H, d = table.concat(px) }
	-- posición de la cámara para el texto
	local cf = cam.CFrame
	out.cam = { r1(cf.Position.X), r1(cf.Position.Y), r1(cf.Position.Z) }
end
out.t = r1(os.clock() - out.t)
local s = HS:JSONEncode(out)
getgenv().__YXCAP = s
return "LEN=" .. #s
