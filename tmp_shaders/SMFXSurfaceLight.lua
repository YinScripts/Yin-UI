
local v_u_1 = game:GetService("AssetService")
local v_u_2 = game:GetService("Lighting")
local v_u_3 = game:GetService("Players")
local v_u_4 = {}
v_u_4.__index = v_u_4
function v_u_4.new() -- name: new
	-- upvalues: (copy) v_u_4
	local v5 = Instance.new("Folder")
	v5.Name = "SMFXSurfaceLight"
	v5.Archivable = false
	v5.Parent = workspace
	local v6 = {
		["folder"] = nil,
		["pools"] = nil,
		["lines"] = nil,
		["used"] = 0,
		["nextRim"] = 0,
		["pixels"] = nil,
		["nextUpdate"] = 0,
		["failed"] = false,
		["folder"] = v5,
		["pools"] = {},
		["lines"] = {},
		["pixels"] = buffer.create(9216)
	}
	local v7 = v_u_4
	return setmetatable(v6, v7)
end
function v_u_4.destroy(p8) -- name: destroy
	for _, v9 in ipairs(p8.pools) do
		v9.image:Destroy()
		v9.part:Destroy()
	end
	for _, v10 in ipairs(p8.lines) do
		v10:Destroy()
	end
	p8.folder:Destroy()
end
function v_u_4.pool(p11, p12) -- name: pool
	-- upvalues: (copy) v_u_1
	if p11.pools[p12] then
		return p11.pools[p12]
	end
	local function v13()
		-- upvalues: (ref) v_u_1
		return v_u_1:CreateEditableImage({
			["Size"] = Vector2.new(48, 48)
		})
	end
	local v14, v15 = pcall(v13)
	if not (v14 and v15) then
		if not p11.failed then
			p11.failed = true
			warn("[SMShaders] Unable to allocate a surface light image. " .. tostring(v15 or ""))
		end
		return nil
	end
	local v16 = Instance.new("Part")
	v16.Name = "LightPool"
	v16.Anchored = true
	v16.CanCollide = false
	v16.CanQuery = false
	v16.CanTouch = false
	v16.CastShadow = false
	v16.Transparency = 1
	v16.Archivable = false
	local v17 = Instance.new("SurfaceGui")
	v17.Face = Enum.NormalId.Back
	v17.LightInfluence = 0
	v17.Parent = v16
	v17.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	v17.CanvasSize = Vector2.new(192, 192)
	local v18 = Instance.new("ImageLabel")
	v18.Size = UDim2.fromScale(1, 1)
	v18.BackgroundTransparency = 1
	v18.ImageContent = Content.fromObject(v15)
	v18.Parent = v17
	local v19 = {
		["part"] = v16,
		["image"] = v15
	}
	p11.pools[p12] = v19
	return v19
end
local function v_u_29(p20) -- name: faces
	local v21 = p20.CFrame
	local v22 = p20.Size / 2
	local v23 = {
		{
			v21.RightVector,
			v22.X,
			v21.LookVector,
			v22.Z,
			v22.Y
		},
		{
			v21.UpVector,
			v22.Y,
			v21.RightVector,
			v22.X,
			v22.Z
		},
		{
			v21.LookVector,
			v22.Z,
			v21.RightVector,
			v22.X,
			v22.Y
		}
	}
	local v24 = {}
	for _, v25 in ipairs(v23) do
		for v26 = -1, 1, 2 do
			local v27 = v25[1] * v26
			local v28 = {
				["normal"] = v27,
				["center"] = v21.Position + v27 * v25[2],
				["u"] = v25[3],
				["v"] = v27:Cross(v25[3]),
				["halfU"] = v25[4],
				["halfV"] = v25[5]
			}
			table.insert(v24, v28)
		end
	end
	return v24
end
local function v_u_36(p30, p31) -- name: facing
	-- upvalues: (copy) v_u_29
	local v32 = 0.05
	local v33 = nil
	for _, v34 in ipairs((v_u_29(p30))) do
		local v35 = (p31 - v34.center):Dot(v34.normal)
		if v32 >= v35 then
			continue
		end
		v33 = v34
		v32 = v35
	end
	return v33, v32
end
function v_u_4.paint(p37, p38, p39, p40, p41) -- name: paint
	local v42 = p41.range
	local v43 = math.min(v42, 40)
	local v44 = v43 * v43 - p40 * p40
	local v45 = math.sqrt(v44)
	local v46 = p41.position - p39.center
	local v47 = v46:Dot(p39.u)
	local v48 = v46:Dot(p39.v)
	local v49 = v47 - v45
	local v50 = -p39.halfU
	local v51 = math.max(v49, v50)
	local v52 = v47 + v45
	local v53 = p39.halfU
	local v54 = math.min(v52, v53)
	local v55 = v48 - v45
	local v56 = -p39.halfV
	local v57 = math.max(v55, v56)
	local v58 = v48 + v45
	local v59 = p39.halfV
	local v60 = math.min(v58, v59)
	local v61 = v54 - v51
	local v62 = v60 - v57
	if v61 < 0.1 or v62 < 0.1 then
		return false
	end
	local v63 = table.concat
	local v64 = {}
	local v65 = p41.position
	local v66 = tostring(v65)
	local v67 = p41.color
	local v68 = tostring(v67)
	local v69 = p41.dir
	local v70 = tostring(v69)
	local v71 = p41.angle or 0
	local v72 = p41.strength
	local v73 = p39.center
	local v74 = tostring(v73)
	local v75 = p39.normal
	__set_list(v64, 1, {v66, v68, v43, v70, v71, v72, v74, tostring(v75), p39.halfU, p39.halfV})
	local v76 = v63(v64, "|")
	if p38.signature ~= v76 then
		p38.signature = v76
		local v77 = p41.color
		local v78 = v77.R * 255
		local v79 = math.floor(v78)
		local v80 = v77.G * 255
		local v81 = math.floor(v80)
		local v82 = bit32.lshift(v81, 8)
		local v83 = v77.B * 255
		local v84 = math.floor(v83)
		local v85 = bit32.lshift(v84, 16)
		local v86 = bit32.bor(v79, v82, v85)
		local v87 = p41.strength
		local v88 = math.min(v87, 1.4) * 0.8 * 255
		for v89 = 0, 47 do
			local v90 = v60 - (v89 + 0.5) / 48 * v62 - v48
			for v91 = 0, 47 do
				local v92 = v51 + (v91 + 0.5) / 48 * v61 - v47
				local v93 = v92 * v92 + v90 * v90 + p40 * p40
				local v94 = math.sqrt(v93)
				local v95 = 1 - v94 / v43
				local v96 = math.max(v95, 0)
				local v97 = 0.35 + 0.65 * p40 / math.max(v94, 0.01)
				local v98
				if p41.dir then
					local v99 = p41.angle or 90
					local v100 = math.clamp(v99, 1, 180) / 2
					local v101 = math.rad(v100)
					local v102 = math.cos(v101)
					local v103 = (p39.u * v92 + p39.v * v90 - p39.normal * p40).Unit:Dot(p41.dir) - v102
					local v104 = 1 - v102
					local v105 = v103 / math.max(v104, 0.05) * 2
					v98 = math.clamp(v105, 0, 1)
				else
					v98 = 1
				end
				local v106 = v96 * v96 * v97 * v98 * v88
				local v107 = math.floor(v106)
				local v108 = math.min(v107, 255)
				local v109 = p37.pixels
				local v110 = (v89 * 48 + v91) * 4
				local v111 = bit32.lshift(v108, 24)
				local v112 = bit32.bor(v86, v111)
				buffer.writeu32(v109, v110, v112)
			end
		end
		p38.image:WritePixelsBuffer(Vector2.zero, Vector2.new(48, 48), p37.pixels)
	end
	local v113 = p39.center + p39.u * (v51 + v61 / 2) + p39.v * (v57 + v62 / 2) + p39.normal * 0.015
	p38.part.Size = Vector3.new(v61, v62, 0.01)
	p38.part.CFrame = CFrame.fromMatrix(v113, p39.u, p39.v, p39.normal)
	p38.part.Parent = p37.folder
	return true
end
local function v_u_121(p114, p115) -- name: nearest
	local v_u_116 = p114.CFrame.Position
	local v117 = table.clone(p115)
	table.sort(v117, function(p118, p119)
		-- upvalues: (copy) v_u_116
		return (p118.position - v_u_116).Magnitude < (p119.position - v_u_116).Magnitude
	end)
	for v120 = #v117, 7, -1 do
		v117[v120] = nil
	end
	return v117
end
function v_u_4.occluded(p122, p123, p124, p125) -- name: occluded
	local v126 = p123.position - p124.center
	local v127 = p124.center
	local v128 = p124.u
	local v129 = v126:Dot(p124.u)
	local v130 = -p124.halfU
	local v131 = p124.halfU
	local v132 = v127 + v128 * math.clamp(v129, v130, v131)
	local v133 = p124.v
	local v134 = v126:Dot(p124.v)
	local v135 = -p124.halfV
	local v136 = p124.halfV
	local v137 = v132 + v133 * math.clamp(v134, v135, v136) + p124.normal * 0.05 - p123.position
	if p123.dir and v137.Magnitude > 0.01 then
		local v138 = p123.angle or 90
		local v139 = math.clamp(v138, 1, 180) / 2
		local v140 = math.rad(v139)
		local v141 = math.cos(v140)
		if v137.Unit:Dot(p123.dir) < v141 - 0.15 then
			return true
		end
	end
	if not p122.params then
		p122.params = RaycastParams.new()
		p122.params.FilterType = Enum.RaycastFilterType.Exclude
	end
	p122.params.FilterDescendantsInstances = { p122.folder, p123.part }
	local v142 = workspace:Raycast(p123.position, v137, p122.params)
	local v143
	if v142 == nil or v142.Instance == p125 then
		v143 = false
	else
		v143 = v142.Instance.Transparency < 0.5
	end
	return v143
end
function v_u_4.updatePools(p144, p145) -- name: updatePools
	-- upvalues: (copy) v_u_36
	local v146 = 0
	for _, v147 in ipairs(p145) do
		local v148 = ipairs
		local v149 = workspace
		local v150 = v147.position
		local v151 = v147.range
		local v152 = 0
		for _, v153 in v148(v149:GetPartBoundsInRadius(v150, (math.min(v151, 40)))) do
			if v146 >= 12 or v152 >= 3 then
				break
			end
			if v153 == v147.part then
				continue
			end
			local v154 = v153:IsA("Part")
			if v154 then
				if v153.Shape == Enum.PartType.Block and v153.Transparency < 0.5 then
					v154 = v153.Material ~= Enum.Material.Neon
				else
					v154 = false
				end
			end
			if not v154 then
				continue
			end
			local v155, v156 = v_u_36(v153, v147.position)
			if not v155 then
				continue
			end
			local v157 = v147.range
			if v156 >= math.min(v157, 40) or p144:occluded(v147, v155, v153) then
				continue
			end
			local v158 = p144:pool(v146 + 1)
			if not (v158 and p144:paint(v158, v155, v156, v147)) then
				continue
			end
			v146 = v146 + 1
			v152 = v152 + 1
		end
	end
	for v159 = v146 + 1, #p144.pools do
		p144.pools[v159].part.Parent = nil
	end
end
function v_u_4.line(p160, p161, p162, p163, p164) -- name: line
	if p160.used < 120 then
		p160.used = p160.used + 1
		local v165 = p160.lines[p160.used]
		if not v165 then
			v165 = Instance.new("LineHandleAdornment")
			v165.Adornee = workspace.Terrain
			v165.Thickness = 3
			v165.Archivable = false
			v165.Parent = p160.folder
			p160.lines[p160.used] = v165
		end
		v165.CFrame = CFrame.lookAt(p161, p162)
		v165.Length = (p162 - p161).Magnitude
		v165.Color3 = p163
		v165.Transparency = 1 - math.min(p164, 0.9)
		v165.Visible = true
	end
end
local function v_u_186(p166, p167, p168, p169, p170, p171) -- name: rimPower
	local v172 = Color3.new(1, 1, 1)
	local v173
	if p169.Y > 0 then
		local v174 = p166:Dot(p169)
		local v175 = math.max(v174, 0)
		local v176 = -p169:Dot(p168)
		v173 = v175 * (math.max(v176, 0) * 0.75 + 0.25)
	else
		v173 = 0
	end
	for _, v177 in ipairs(p170) do
		local v178 = v177.position - p167
		local v179 = v178.Magnitude
		if v177.part == p171 or (v179 >= v177.range or v179 <= 0.01) then
			continue
		end
		local v180 = v178 / v179
		local v181 = (1 - v179 / v177.range) * v177.strength * 1.5
		local v182 = p166:Dot(v180)
		local v183 = v181 * math.max(v182, 0)
		local v184 = -v180:Dot(p168)
		local v185 = v183 * (math.max(v184, 0) * 0.65 + 0.35)
		if v173 >= v185 then
			continue
		end
		v172 = v177.color
		v173 = v185
	end
	return v173 * 1, v172
end
function v_u_4.rimBall(p187, p188, p189, p190, p191) -- name: rimBall
	-- upvalues: (copy) v_u_186
	local v192 = p188.Position
	local v193 = p188.Size.X
	local v194 = p188.Size.Y
	local v195 = p188.Size.Z
	local v196 = math.min(v193, v194, v195) / 2
	local v197 = p189 - v192
	local v198 = v197.Magnitude
	if v198 > v196 * 1.05 then
		local v199 = v197 / v198
		local v200 = v199.Y
		local v201 = v199:Cross(math.abs(v200) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)).Unit
		local v202 = v199:Cross(v201)
		local v203 = v192 + v199 * (v196 * v196 / v198)
		local v204 = 1 - (v196 / v198) ^ 2
		local v205 = v196 * math.sqrt(v204) * 1.01
		for v206 = 0, 19 do
			local v207 = v206 / 20 * 3.141592653589793 * 2
			local v208 = (v206 + 1) / 20 * 3.141592653589793 * 2
			local v209 = (v207 + v208) / 2
			local v210 = v201 * math.cos(v209) + v202 * math.sin(v209)
			local v211, v212 = v_u_186(v210, v192 + v210 * v196, v199, p190, p191, p188)
			if v211 <= 0.08 then
				continue
			end
			p187:line(v203 + (v201 * math.cos(v207) + v202 * math.sin(v207)) * v205, v203 + (v201 * math.cos(v208) + v202 * math.sin(v208)) * v205, v212, v211)
		end
	end
end
function v_u_4.rimBox(p213, p214, p215, p216, p217) -- name: rimBox
	-- upvalues: (copy) v_u_186
	local v218 = p214.CFrame
	local v219 = p214.Size / 2
	local v220 = { v218.RightVector, v218.UpVector, -v218.LookVector }
	local v221 = { v219.X, v219.Y, v219.Z }
	for v222 = 1, 3 do
		local v223 = v222 % 3 + 1
		local v224 = (v222 + 1) % 3 + 1
		for v225 = -1, 1, 2 do
			for v226 = -1, 1, 2 do
				local v227 = v220[v223] * v225
				local v228 = v220[v224] * v226
				local v229 = v218.Position + v227 * v221[v223] + v228 * v221[v224]
				local v230 = (p215 - v229):Dot(v227) > 0
				if v230 == ((p215 - v229):Dot(v228) > 0) then
					continue
				end
				local v231, v232 = v_u_186(v230 and v228 and v228 or v227, v229, (p215 - v229).Unit, p216, p217, p214)
				if v231 <= 0.08 then
					continue
				end
				local v233 = v220[v222] * v221[v222]
				local v234 = (v227 + v228) * 0.01
				p213:line(v229 - v233 + v234, v229 + v233 + v234, v232, v231)
			end
		end
	end
end
local v_u_235 = nil
local v_u_236 = 0
local function v_u_258(p237) -- name: rimTargets
	-- upvalues: (ref) v_u_235, (ref) v_u_236, (copy) v_u_3
	if v_u_235 and os.clock() - v_u_236 < 0.4 then
		return v_u_235
	end
	local v_u_238 = p237.CFrame.Position
	local v_u_239 = {}
	local v_u_240 = {}
	local v241 = {}
	local function v249(p242) -- name: add
		-- upvalues: (copy) v_u_240, (copy) v_u_239, (copy) v_u_238
		local v243 = p242.Size
		if not v_u_240[p242] and (p242.Transparency < 0.5 and p242.Material ~= Enum.Material.Neon) then
			local v244 = v243.X
			local v245 = v243.Y
			local v246 = v243.Z
			if math.max(v244, v245, v246) <= 60 then
				v_u_240[p242] = true
				local v247 = v_u_239
				local v248 = {
					["part"] = p242,
					["distance"] = (p242.Position - v_u_238).Magnitude
				}
				table.insert(v247, v248)
				return
			end
		end
	end
	for _, v250 in ipairs(v_u_3:GetPlayers()) do
		local v251 = v250.Character
		if not v251 then
			continue
		end
		v241[v251] = true
		for _, v252 in ipairs(v251:GetChildren()) do
			if not v252:IsA("BasePart") or (v252.Name == "HumanoidRootPart" or v252.Name == "Head") then
				continue
			end
			v249(v252)
		end
	end
	for _, v253 in ipairs(workspace:GetPartBoundsInRadius(v_u_238, 50)) do
		local v254 = v253:FindFirstAncestorOfClass("Model")
		if not v253:IsA("Part") or v253.Shape ~= Enum.PartType.Block and v253.Shape ~= Enum.PartType.Ball or v254 and v241[v254] then
			continue
		end
		v249(v253)
	end
	table.sort(v_u_239, function(p255, p256)
		return p255.distance < p256.distance
	end)
	local v257 = os.clock()
	v_u_235 = v_u_239
	v_u_236 = v257
	return v_u_239
end
function v_u_4.updateRim(p259, p260, p261) -- name: updateRim
	-- upvalues: (copy) v_u_2, (copy) v_u_258
	local v262 = p260.CFrame.Position
	local v263 = v_u_2:GetSunDirection()
	p259.used = 0
	for _, v264 in ipairs((v_u_258(p260))) do
		if p259.used >= 120 then
			break
		end
		local v265 = v264.part
		if v265:IsA("Part") and v265.Shape == Enum.PartType.Ball then
			p259:rimBall(v265, v262, v263, p261)
		else
			p259:rimBox(v265, v262, v263, p261)
		end
	end
	for v266 = p259.used + 1, #p259.lines do
		p259.lines[v266].Visible = false
	end
end
function v_u_4.step(p267, p268, p269) -- name: step
	-- upvalues: (copy) v_u_121
	if p267.folder.Parent ~= workspace then
		return false
	end
	local v270 = os.clock()
	if p267.nextUpdate <= v270 then
		p267.nextUpdate = v270 + 0.16666666666666666
		p267.nearby = v_u_121(p268, p269)
		p267:updatePools(p267.nearby)
	end
	if p267.nextRim <= v270 then
		p267.nextRim = v270 + 0.05
		p267:updateRim(p268, p267.nearby or {})
	end
	return true
end
return v_u_4