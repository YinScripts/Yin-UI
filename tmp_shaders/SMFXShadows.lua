
local v_u_1 = game:GetService("AssetService")
local v_u_2 = game:GetService("Lighting")
local v_u_3 = game:GetService("Players")
local v_u_4 = {}
v_u_4.__index = v_u_4
local v_u_5 = OverlapParams.new()
v_u_5.MaxParts = 600
function v_u_4.new() -- name: new
	-- upvalues: (copy) v_u_2, (copy) v_u_4
	local v6 = Instance.new("Folder")
	v6.Name = "SMFXShadows"
	v6.Archivable = false
	v6.Parent = workspace
	local v7 = {
		["folder"] = nil,
		["entries"] = nil,
		["pool"] = nil,
		["created"] = 0,
		["lights"] = nil,
		["highlights"] = nil,
		["queue"] = nil,
		["cursor"] = 1,
		["nextSelect"] = 0,
		["wanted"] = nil,
		["failed"] = false,
		["mask"] = nil,
		["temp"] = nil,
		["pixels"] = nil,
		["folder"] = v6,
		["entries"] = {},
		["pool"] = {},
		["lights"] = {},
		["highlights"] = {},
		["queue"] = {},
		["wanted"] = v_u_2.GlobalShadows,
		["mask"] = table.create(2304, 0),
		["temp"] = table.create(2304, 0),
		["pixels"] = buffer.create(9216)
	}
	local v8 = v_u_4
	local v_u_9 = setmetatable(v7, v8)
	v_u_2.GlobalShadows = false
	v_u_9.connection = v_u_2:GetPropertyChangedSignal("GlobalShadows"):Connect(function()
		-- upvalues: (ref) v_u_2, (copy) v_u_9
		if v_u_2.GlobalShadows then
			v_u_9.wanted = true
			v_u_2.GlobalShadows = false
		end
	end)
	return v_u_9
end
function v_u_4.destroy(p10) -- name: destroy
	-- upvalues: (copy) v_u_2
	p10.connection:Disconnect()
	v_u_2.GlobalShadows = p10.wanted
	for _, v11 in pairs(p10.entries) do
		p10:release(v11)
	end
	for _, v12 in ipairs(p10.pool) do
		v12.image:Destroy()
		v12.part:Destroy()
	end
	local v13 = p10.entries
	table.clear(v13)
	local v14 = p10.pool
	table.clear(v14)
	local v15 = p10.highlights
	table.clear(v15)
	p10.folder:Destroy()
end
function v_u_4.createSlot(p16) -- name: createSlot
	-- upvalues: (copy) v_u_1
	if p16.created >= 90 then
		return nil
	end
	local function v17()
		-- upvalues: (ref) v_u_1
		return v_u_1:CreateEditableImage({
			["Size"] = Vector2.new(48, 48)
		})
	end
	local v18, v19 = pcall(v17)
	if not (v18 and v19) then
		if not p16.failed then
			p16.failed = true
			warn("[SMShaders] Unable to allocate a shadow image. " .. tostring(v19 or ""))
		end
		return nil
	end
	local v20 = Instance.new("Part")
	v20.Name = "Shadow"
	v20.Anchored = true
	v20.CanCollide = false
	v20.CanQuery = false
	v20.CanTouch = false
	v20.CastShadow = false
	v20.Transparency = 1
	v20.Archivable = false
	local v21 = Instance.new("SurfaceGui")
	v21.Face = Enum.NormalId.Back
	v21.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	v21.CanvasSize = Vector2.new(192, 192)
	v21.LightInfluence = 0
	local v22 = Instance.new("ImageLabel")
	v22.Size = UDim2.fromScale(1, 1)
	v22.BackgroundTransparency = 1
	v22.ImageContent = Content.fromObject(v19)
	v22.Parent = v21
	v21.Parent = v20
	p16.created = p16.created + 1
	return {
		["part"] = v20,
		["image"] = v19
	}
end
function v_u_4.recycle(p23, p24) -- name: recycle
	p24.part.Parent = nil
	local v25 = p23.pool
	table.insert(v25, p24)
end
function v_u_4.release(p26, p27) -- name: release
	if p27.slots then
		for _, v28 in pairs(p27.slots) do
			p26:recycle(v28)
		end
		p27.slots = nil
	end
	p27.signature = nil
end
local function v_u_34(p29) -- name: isCaster
	if not p29:IsA("BasePart") or p29:IsA("Terrain") then
		return false
	end
	if not p29.CastShadow or (p29.Transparency >= 0.5 or p29.Material == Enum.Material.Neon) then
		return false
	end
	local v30 = p29.Size
	local v31 = v30.X
	local v32 = v30.Y
	local v33 = v30.Z
	return math.max(v31, v32, v33) <= 60
end
local function v_u_37(p35) -- name: findCharacter
	local v36 = p35:FindFirstAncestorOfClass("Model")
	while v36 do
		if v36:FindFirstChildOfClass("Humanoid") then
			return v36
		end
		v36 = v36:FindFirstAncestorOfClass("Model")
	end
	return nil
end
function v_u_4.select(p38, p39) -- name: select
	-- upvalues: (copy) v_u_3, (copy) v_u_5, (copy) v_u_37, (copy) v_u_34
	local v40 = p39.CFrame.Position
	local v41 = {}
	local v42 = {}
	for _, v43 in ipairs(v_u_3:GetPlayers()) do
		local v44 = v43.Character
		if not (v44 and v44:IsDescendantOf(workspace)) then
			continue
		end
		local v45 = v44:GetPivot().Position
		if v41[v44] then
			continue
		end
		v41[v44] = true
		local v46 = {
			["key"] = nil,
			["distance"] = nil,
			["character"] = true,
			["key"] = v44,
			["distance"] = (v45 - v40).Magnitude
		}
		table.insert(v42, v46)
	end
	for _, v47 in ipairs(workspace:GetPartBoundsInRadius(v40, 140, v_u_5)) do
		local v48 = v47.Parent:IsA("Model") or v47.Parent:IsA("Accessory")
		if v48 then
			v48 = v_u_37(v47)
		end
		if v48 then
			local v49 = v48:GetPivot().Position
			if v41[v48] then
				continue
			end
			v41[v48] = true
			local v50 = {
				["key"] = nil,
				["distance"] = nil,
				["character"] = true,
				["key"] = v48,
				["distance"] = (v49 - v40).Magnitude
			}
			table.insert(v42, v50)
		else
			if not v_u_34(v47) then
				continue
			end
			local v51 = v47.Position
			if v41[v47] then
				continue
			end
			v41[v47] = true
			local v52 = {
				["key"] = nil,
				["distance"] = nil,
				["character"] = false,
				["key"] = v47,
				["distance"] = (v51 - v40).Magnitude
			}
			table.insert(v42, v52)
		end
	end
	table.sort(v42, function(p53, p54)
		return p53.distance < p54.distance
	end)
	local v55 = p38.queue
	table.clear(v55)
	local v56 = #v42
	local v57 = {}
	for v58 = 1, math.min(40, v56) do
		local v59 = v42[v58]
		local v60 = p38.entries[v59.key] or {
			["key"] = nil,
			["character"] = nil,
			["nextUpdate"] = 0,
			["key"] = v59.key,
			["character"] = v59.character
		}
		v57[v59.key] = v60
		local v61 = p38.queue
		table.insert(v61, v60)
	end
	for v62, v63 in pairs(p38.entries) do
		if v57[v62] then
			continue
		end
		p38:release(v63)
	end
	p38.entries = v57
	p38.cursor = 1
end
local function v_u_67(p64) -- name: casterParts
	-- upvalues: (copy) v_u_34
	if not p64.character then
		return p64.key:IsDescendantOf(workspace) and v_u_34(p64.key) and { p64.key } or {}
	end
	local v65 = {}
	for _, v66 in ipairs(p64.key:GetChildren()) do
		if not v66:IsA("BasePart") or (v66.Name == "HumanoidRootPart" or v66.Transparency >= 0.5) then
			continue
		end
		table.insert(v65, v66)
	end
	return v65
end
local function v_u_87(p68, p69) -- name: shapePoints
	local v70 = p68.CFrame
	local v71 = p68.Size / 2
	local v72 = {}
	if p68.Name ~= "Head" and (not p68:IsA("Part") or p68.Shape ~= Enum.PartType.Ball) then
		if p68.Parent:IsA("Accessory") then
			v71 = v71 * 0.7
		end
		for v73 = -1, 1, 2 do
			for v74 = -1, 1, 2 do
				local v75 = v71 * Vector3.new(v73, v74, -1)
				table.insert(v72, v70:PointToWorldSpace(v75))
				local v76 = v71 * Vector3.new(v73, v74, 1)
				table.insert(v72, v70:PointToWorldSpace(v76))
			end
		end
		return v72
	end
	local v77 = p69.Y
	local v78 = p69:Cross(math.abs(v77) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)).Unit
	local v79 = p69:Cross(v78)
	local v80 = v71.X
	local v81 = v71.Y
	local v82 = v71.Z
	local v83 = math.min(v80, v81, v82)
	for v84 = 1, 12 do
		local v85 = v84 / 12 * 3.141592653589793 * 2
		local v86 = v70.Position + (v78 * math.cos(v85) + v79 * math.sin(v85)) * v83
		table.insert(v72, v86)
	end
	return v72
end
local function v_u_98(p88) -- name: convexHull
	table.sort(p88, function(p89, p90)
		if p89.X == p90.X then
			return p89.Y < p90.Y
		else
			return p89.X < p90.X
		end
	end)
	local v91 = {}
	for v92 = 1, 2 do
		local v93 = #v91
		for v94 = 1, #p88 do
			local v95 = p88[v92 == 1 and v94 and v94 or #p88 - v94 + 1]
			while #v91 >= v93 + 2 do
				local v96 = v91[#v91 - 1]
				local v97 = v91[#v91]
				if (v97.X - v96.X) * (v95.Y - v96.Y) - (v97.Y - v96.Y) * (v95.X - v96.X) > 0 then
					break
				end
				table.remove(v91)
			end
			table.insert(v91, v95)
		end
		table.remove(v91)
	end
	return v91
end
local function v_u_115(p99, p100) -- name: fill
	for v101 = 0, 47 do
		local v102 = v101 + 0.5
		local v103 = (1 / 0)
		local v104 = (-1 / 0)
		for v105, v106 in ipairs(p100) do
			local v107 = p100[v105 % #p100 + 1]
			if (v106.Y > v102 or v102 >= v107.Y) and (v107.Y > v102 or v102 >= v106.Y) then
				continue
			end
			local v108 = v106.X + (v102 - v106.Y) / (v107.Y - v106.Y) * (v107.X - v106.X)
			v103 = math.min(v103, v108)
			v104 = math.max(v104, v108)
		end
		if v103 >= v104 then
			break
		end
		local v109 = v103 + 0.5
		local v110 = math.floor(v109)
		local v111 = math.max(v110, 0)
		local v112 = v104 - 0.5
		local v113 = math.floor(v112)
		for v114 = v111, math.min(v113, 47) do
			p99[v101 * 48 + v114 + 1] = 1
		end
	end
end
local function v_u_127(p116, p117, p118, p119, p120) -- name: blur
	local v121 = p118 * 2 + 1
	for v122 = 0, 47 do
		local v123 = v122 * p120 + 1
		local v124 = 0
		for v125 = 0, p118 - 1 do
			v124 = v124 + p116[v123 + v125 * p119]
		end
		for v126 = 0, 47 do
			if v126 + p118 < 48 then
				v124 = v124 + p116[v123 + (v126 + p118) * p119]
			end
			if v126 - p118 - 1 >= 0 then
				v124 = v124 - p116[v123 + (v126 - p118 - 1) * p119]
			end
			p117[v123 + v126 * p119] = v124 / v121
		end
	end
end
function v_u_4.cast(_, p128, p129, p130) -- name: cast
	local v131 = RaycastParams.new()
	v131.FilterType = Enum.RaycastFilterType.Exclude
	local v132 = table.clone(p130)
	for _ = 1, 3 do
		v131.FilterDescendantsInstances = v132
		local v133 = workspace:Raycast(p128, p129, v131)
		if not v133 then
			return nil
		end
		if v133.Instance:IsA("Terrain") or v133.Instance.Transparency < 0.5 then
			return v133
		end
		local v134 = v133.Instance
		table.insert(v132, v134)
	end
	return nil
end
function v_u_4.ignoreList(p135, p136) -- name: ignoreList
	-- upvalues: (copy) v_u_3
	local v137 = { p135.folder, p136.key }
	for _, v138 in ipairs(v_u_3:GetPlayers()) do
		if not v138.Character then
			continue
		end
		local v139 = v138.Character
		table.insert(v137, v139)
	end
	return v137
end
local function v_u_148(p140, p141) -- name: faceAxis
	if not p140:IsA("Part") or p140.Shape ~= Enum.PartType.Block then
		return nil
	end
	local v142 = p140.CFrame
	local v143 = false
	local v144 = nil
	for _, v145 in ipairs({ v142.RightVector, v142.UpVector, v142.LookVector }) do
		local v146 = v145:Dot(p141)
		local v147 = math.abs(v146)
		if v147 > 0.99 then
			v143 = true
		else
			if v147 >= 0.1 then
				continue
			end
			v144 = v145
		end
	end
	return v143 and v144 and v144 or nil
end
function v_u_4.receivers(p149, p150, p151, p152, p153) -- name: receivers
	-- upvalues: (copy) v_u_148
	local v154 = p149:ignoreList(p150)
	local v155 = p153.Y
	local v156 = p153:Cross(math.abs(v155) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)).Unit
	local v157 = p153:Cross(v156)
	local v158 = {}
	local v159 = {}
	for v160 = 0, 8 do
		local v161
		if v160 > 0 then
			local v162 = v160 / 8 * 3.141592653589793 * 2
			v161 = (v156 * math.cos(v162) + v157 * math.sin(v162)) * p152
		else
			v161 = Vector3.new(0, 0, 0)
		end
		local v163 = p149:cast(p151 + v161 + p153 * (v160 > 0 and p152 and p152 or 0), -p153 * 200, v154)
		if not v163 then
			continue
		end
		local v164
		if v163.Instance:IsA("Terrain") then
			v164 = true
		else
			local v165 = v163.Instance:FindFirstAncestorOfClass("Model")
			if v165 and v165:FindFirstChildOfClass("Humanoid") then
				v164 = false
			else
				v164 = v_u_148(v163.Instance, v163.Normal) ~= nil
			end
		end
		if not v164 or (v163.Normal:Dot(p153) < 0.15 or (v163.Position - p151):Dot(p153) > p152 * 0.25) then
			continue
		end
		local v166 = v163.Normal
		local v167 = string.format
		local v168 = v166.X * 10 + 0.5
		local v169 = math.floor(v168)
		local v170 = v166.Y * 10 + 0.5
		local v171 = math.floor(v170)
		local v172 = v166.Z * 10 + 0.5
		local v173 = math.floor(v172)
		local v174 = v163.Position:Dot(v166) * 5 + 0.5
		local v175 = v167("%d:%d:%d:%d", v169, v171, v173, (math.floor(v174)))
		if not v159[v163.Instance] then
			v159[v163.Instance] = {}
		end
		if v159[v163.Instance][v175] or #v158 >= 2 then
			continue
		end
		v159[v163.Instance][v175] = true
		table.insert(v158, v163)
	end
	return v158
end
function v_u_4.pickLight(p176, p177, p178, p179) -- name: pickLight
	local v180 = 0.05
	local v181 = nil
	local v182 = 0
	local v183 = nil
	for _, v184 in ipairs(p176.lights) do
		local v185 = (v184.position - p178).Magnitude
		if v184.part == p177.key or (p179 >= v185 or v185 >= v184.range) then
			continue
		end
		local v186 = (1 - v185 / v184.range) * v184.strength * 2
		local v187 = math.clamp(v186, 0, 1)
		if v184.dir then
			local v188 = v184.angle or 90
			local v189 = math.clamp(v188, 1, 180) / 2
			local v190 = math.rad(v189)
			local v191 = math.cos(v190)
			local v192 = (p178 - v184.position).Unit:Dot(v184.dir) - v191
			local v193 = 1 - v191
			local v194 = v192 / math.max(v193, 0.05) * 2
			v187 = v187 * math.clamp(v194, 0, 1)
		end
		if v184.object == p177.lightObject then
			v182 = v187
			v181 = v184
		end
		if v180 >= v187 then
			continue
		end
		v183 = v184
		v180 = v187
	end
	if v181 and v182 > 0.05 then
		if v180 * 0.75 > v182 then
			v182 = v180
			v181 = v183
		end
	else
		v182 = v180
		v181 = v183
	end
	local v195
	if v181 then
		v195 = v181.object
	else
		v195 = v181
	end
	p177.lightObject = v195
	if v181 then
		local v196 = p176:ignoreList(p177)
		local v197 = v181.part
		table.insert(v196, v197)
		if p176:cast(p178, v181.position - p178, v196) then
			return nil, 0
		else
			return v181, v182
		end
	else
		return nil, 0
	end
end
local function v_u_215(p198, p199, p200, p201) -- name: receiverBounds
	local v202 = p198.Instance
	if not v202:IsA("Part") or v202.Shape ~= Enum.PartType.Block then
		return nil
	end
	local v203 = v202.CFrame
	local v204 = v202.Size / 2
	local v205 = (1 / 0)
	local v206 = (1 / 0)
	local v207 = (-1 / 0)
	local v208 = (-1 / 0)
	for v209 = -1, 1, 2 do
		for v210 = -1, 1, 2 do
			for v211 = -1, 1, 2 do
				local v212 = v203:PointToWorldSpace(v204 * Vector3.new(v209, v210, v211)) - p199
				local v213 = v212:Dot(p200)
				local v214 = v212:Dot(p201)
				v205 = math.min(v205, v213)
				v207 = math.max(v207, v213)
				v206 = math.min(v206, v214)
				v208 = math.max(v208, v214)
			end
		end
	end
	return v205, v207, v206, v208
end
local function v_u_233(p216, p217, p218) -- name: abovePlane
	local v219 = #p216
	local v220 = table.create(v219)
	local v221 = (-1 / 0)
	local v222 = {}
	for v223, v224 in ipairs(p216) do
		v220[v223] = (v224 - p217):Dot(p218)
		local v225 = v220[v223]
		v221 = math.max(v221, v225)
		if v220[v223] < -0.05 then
			continue
		end
		table.insert(v222, v224)
	end
	if v221 <= 0.1 then
		return nil
	end
	if #v222 < #p216 then
		for v226 = 1, #p216 do
			for v227 = v226 + 1, #p216 do
				local v228 = v220[v226]
				local v229 = v220[v227]
				if v228 < -0.05 == (v229 < -0.05) then
					continue
				end
				local v230 = p216[v226]
				local v231 = p216[v227]
				local v232 = v228 / (v228 - v229)
				table.insert(v222, v230:Lerp(v231, v232))
			end
		end
	end
	return v222
end
local function v_u_249(p234) -- name: isBuried
	local v235 = p234.CFrame
	local v236 = p234.Size / 2
	local v237 = {}
	for _, v238 in ipairs(workspace:GetPartBoundsInBox(v235, p234.Size)) do
		if v238 == p234 or (not v238:IsA("Part") or (v238.Shape ~= Enum.PartType.Block or v238.Transparency >= 0.5)) then
			continue
		end
		table.insert(v237, v238)
	end
	for _, v239 in ipairs(v237) do
		local v240 = v239.Size / 2
		local v241 = true
		for v242 = -1, 1, 2 do
			for v243 = -1, 1, 2 do
				for v244 = -1, 1, 2 do
					local v245 = v239.CFrame:PointToObjectSpace(v235:PointToWorldSpace(v236 * Vector3.new(v242, v243, v244)))
					local v246 = v245.X
					if math.abs(v246) <= v240.X + 0.05 then
						local v247 = v245.Y
						if math.abs(v247) <= v240.Y + 0.05 then
							local v248 = v245.Z
							if math.abs(v248) <= v240.Z + 0.05 then
								continue
							end
						end
					end
					v241 = false
				end
			end
		end
		if not v241 then
			break
		end
		return true
	end
	return false
end
function v_u_4.shade(p250, p251, p252, p253, p254) -- name: shade
	if p254.Y <= 0 then
		return 0
	end
	local v255 = p250:ignoreList(p251)
	if not p251.character then
		local v256 = p253.Magnitude * 0.05
		return p250:cast(p252 + Vector3.new(0, v256, 0), p254 * 200, v255) and 1 or 0
	end
	local v257 = 0
	for v258 = -1, 1 do
		local v259 = p253.Y * 0.35 * v258
		if not p250:cast(p252 + Vector3.new(0, v259, 0), p254 * 200, v255) then
			continue
		end
		v257 = v257 + 1
	end
	return v257 / 3
end
function v_u_4.darken(p260, p261, p262) -- name: darken
	local v263 = p260.highlights[p261]
	if not v263 or v263.Parent ~= p260.folder then
		if p262 <= 0 then
			return
		end
		v263 = Instance.new("Highlight")
		v263.FillColor = Color3.new(0, 0, 0)
		v263.FillTransparency = 1
		v263.OutlineTransparency = 1
		v263.DepthMode = Enum.HighlightDepthMode.Occluded
		v263.Adornee = p261
		v263.Parent = p260.folder
		p260.highlights[p261] = v263
	end
	local v264 = 1 - 0.45 * p262
	v263.FillTransparency = v263.FillTransparency + (v264 - v263.FillTransparency) * 0.35
	if p262 <= 0 and v263.FillTransparency > 0.97 then
		v263:Destroy()
		p260.highlights[p261] = nil
	end
end
function v_u_4.contact(p265, p266, p267, p268) -- name: contact
	-- upvalues: (copy) v_u_148
	local v269 = -(p268.Magnitude / 2 + 1.5)
	local v270 = p265:cast(p267, Vector3.new(0, v269, 0), p265:ignoreList(p266))
	if v270 and v270.Normal.Y >= 0.7 then
		local v271
		if v270.Instance:IsA("Terrain") then
			v271 = true
		else
			local v272 = v270.Instance:FindFirstAncestorOfClass("Model")
			if v272 and v272:FindFirstChildOfClass("Humanoid") then
				v271 = false
			else
				v271 = v_u_148(v270.Instance, v270.Normal) ~= nil
			end
		end
		if v271 then
			local v273
			if p266.character then
				v273 = p268.Y / 2
			else
				local v274 = p266.key.CFrame
				local v275 = v274.RightVector.Y
				local v276 = math.abs(v275) * p268.X
				local v277 = v274.UpVector.Y
				local v278 = v276 + math.abs(v277) * p268.Y
				local v279 = v274.LookVector.Y
				v273 = (v278 + math.abs(v279) * p268.Z) / 2
			end
			local v280 = p267.Y - v273 - v270.Position.Y
			local v281 = math.max(v280, 0)
			if v281 >= 1.5 then
				return nil
			else
				return v270, (1 - v281 / 1.5) * 0.25
			end
		end
	end
	return nil
end
function v_u_4.paint(p282, p283, p284, p285, p286, p287, p288, p289) -- name: paint
	-- upvalues: (copy) v_u_148, (copy) v_u_233, (copy) v_u_87, (copy) v_u_215, (copy) v_u_115, (copy) v_u_98, (copy) v_u_127
	local v290 = p285.Normal
	local v291 = p285.Position
	local v292 = not p285.Instance:IsA("Terrain")
	if v292 then
		v292 = v_u_148(p285.Instance, v290)
	end
	if not v292 then
		local v293 = v290.Y
		v292 = v290:Cross(math.abs(v293) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(0, 0, 1)).Unit
	end
	local v294 = v290:Cross(v292).Unit
	local v295 = (-1 / 0)
	local v296 = (1 / 0)
	local v297 = 0
	local v298 = {}
	local v299 = (-1 / 0)
	local v300 = 0
	local v301 = (1 / 0)
	for _, v302 in ipairs(p284) do
		local v303 = v_u_233(v_u_87(v302, p286(v302.Position)), v291, v290)
		local v304 = {}
		for _, v305 in ipairs(v303 or {}) do
			local v306 = p286(v305)
			local v307 = v306:Dot(v290)
			local v308
			if v307 > 0.03 then
				local v309 = (v305 - v291):Dot(v290) / v307
				v308 = math.clamp(v309, 0, p287) or p287
			else
				v308 = p287
			end
			local v310 = v305 - v306 * v308 - v291
			local v311 = v310:Dot(v292)
			local v312 = v310:Dot(v294)
			v301 = math.min(v301, v311)
			v295 = math.max(v295, v311)
			v296 = math.min(v296, v312)
			v299 = math.max(v299, v312)
			v297 = v297 + v308
			v300 = v300 + 1
			local v313 = Vector2.new
			table.insert(v304, v313(v311, v312))
		end
		if #v304 <= 2 then
			break
		end
		table.insert(v298, v304)
	end
	if v300 == 0 then
		return false
	end
	local v314 = p289 or v297 / v300 * 0.045 + 0.45
	local v315 = v301 - v314 * 2
	local v316 = v295 + v314 * 2
	local v317 = v296 - v314 * 2
	local v318 = v299 + v314 * 2
	local v319 = v316 - v315
	local v320 = v318 - v317
	if v319 > 500 or v320 > 500 then
		return false
	end
	local v321, v322, v323, v324 = v_u_215(p285, v291, v292, v294)
	if v321 and (v316 < v321 or (v322 < v315 or (v318 < v323 or v324 < v317))) then
		return false
	end
	local v325 = p282.mask
	local v326 = p282.temp
	for v327 = 1, 2304 do
		v325[v327] = 0
	end
	for _, v328 in ipairs(v298) do
		for v329, v330 in ipairs(v328) do
			v328[v329] = Vector2.new((v330.X - v315) / v319 * 48, (v318 - v330.Y) / v320 * 48)
		end
		v_u_115(v325, (v_u_98(v328)))
	end
	local v331 = v314 / v319 * 48 * 0.7 + 0.5
	local v332 = math.floor(v331)
	local v333 = math.clamp(v332, 1, 10)
	local v334 = v314 / v320 * 48 * 0.7 + 0.5
	local v335 = math.floor(v334)
	local v336 = math.clamp(v335, 1, 10)
	for _ = 1, 2 do
		v_u_127(v325, v326, v333, 1, 48)
		v_u_127(v326, v325, v336, 48, 1)
	end
	local v337 = p282.pixels
	for v338 = 0, 47 do
		local v339 = v318 - (v338 + 0.5) / 48 * v320
		for v340 = 0, 47 do
			local v341 = v338 * 48 + v340
			local v342 = v325[v341 + 1]
			if v321 then
				local v343 = v315 + (v340 + 0.5) / 48 * v319
				v342 = (v343 < v321 or (v322 < v343 or (v339 < v323 or v324 < v339))) and 0 or v342
			end
			local v344 = ((v340 == 0 or (v338 == 0 or (v340 == 47 or v338 == 47))) and 0 or v342) * p288
			local v345 = math.clamp(v344, 0, 1) * 255
			local v346 = math.floor(v345)
			local v347 = v341 * 4
			local v348 = bit32.lshift(v346, 24)
			buffer.writeu32(v337, v347, v348)
		end
	end
	p283.image:WritePixelsBuffer(Vector2.zero, Vector2.new(48, 48), v337)
	local v349 = v291 + v292 * (v315 + v319 / 2) + v294 * (v317 + v320 / 2) + v290 * 0.03
	p283.part.Size = Vector3.new(v319, v320, 0.02)
	p283.part.CFrame = CFrame.fromMatrix(v349, v292, v294, v290)
	p283.part.Parent = p282.folder
	return true
end
function v_u_4.draw(p350, p351, p_u_352, p353) -- name: draw
	-- upvalues: (copy) v_u_67, (copy) v_u_249
	local v354 = v_u_67(p351)
	if #v354 == 0 or not p351.character and v_u_249(p351.key) then
		p350:release(p351)
		return
	else
		local v355, v356
		if p351.character then
			local v357
			v357, v355 = p351.key:GetBoundingBox()
			v356 = v357.Position
		else
			v356 = p351.key.Position
			v355 = p351.key.Size
		end
		local v358 = v355.Magnitude / 2
		local v359 = math.clamp(v358, 0.5, 30)
		local v360, v361 = p350:pickLight(p351, v356, v359)
		local v362 = {}
		local v363 = p351.character and (p350:shade(p351, v356, v355, p_u_352) or 0) or 0
		if p351.character then
			p350:darken(p351.key, p353 > 0 and v363 and v363 or 0)
		end
		local v364 = p353 * (1 - v361 * 0.9) * (1 - v363)
		if v364 > 0.02 then
			table.insert(v362, {
				["name"] = "sun",
				["strength"] = nil,
				["reach"] = 200,
				["direction"] = nil,
				["toLight"] = nil,
				["strength"] = v364,
				["direction"] = p_u_352,
				["toLight"] = function() -- name: toLight
					-- upvalues: (copy) p_u_352
					return p_u_352
				end
			})
		end
		if v360 then
			local v_u_365 = v360.position
			local v366 = {
				["name"] = "light",
				["strength"] = nil,
				["reach"] = nil,
				["direction"] = nil,
				["toLight"] = nil,
				["strength"] = 0.55 * v361
			}
			local v367 = v360.range
			local v368 = v359 * 10
			v366.reach = math.min(v367, v368)
			v366.direction = (v_u_365 - v356).Unit
			function v366.toLight(p369) -- name: toLight
				-- upvalues: (copy) v_u_365
				return (v_u_365 - p369).Unit
			end
			table.insert(v362, v366)
		end
		local v370 = {}
		local v371 = {}
		for _, v372 in ipairs(v362) do
			for v373, v374 in ipairs(p350:receivers(p351, v356, v359, v372.direction)) do
				local v375 = {
					["cast"] = v372,
					["hit"] = v374,
					["key"] = v372.name .. v373
				}
				table.insert(v370, v375)
				local v376 = table.concat
				local v377 = {}
				local v378 = v372.name
				local v379 = v372.direction
				local v380 = tostring(v379)
				local v381 = v372.strength * 25
				local v382 = math.floor(v381)
				local v383 = tostring(v382)
				local v384 = v374.Instance.Name
				local v385 = tostring(v384)
				local v386 = v374.Normal
				local v387 = tostring(v386)
				local v388 = v374.Position:Dot(v374.Normal) * 10
				local v389 = math.floor(v388)
				__set_list(v377, 1, {v378, v380, v383, v385, v387, (tostring(v389))})
				table.insert(v371, v376(v377, ","))
				if v374.Instance:IsA("Terrain") then
					continue
				end
				local v390 = v374.Instance.CFrame
				local v391 = tostring(v390)
				local v392 = v374.Instance.Size
				local v393 = v391 .. tostring(v392)
				table.insert(v371, v393)
			end
		end
		local v394, v395 = p350:contact(p351, v356, v355)
		if v394 then
			table.insert(v370, {
				["cast"] = nil,
				["hit"] = nil,
				["key"] = "contact",
				["cast"] = {
					["name"] = "contact",
					["strength"] = nil,
					["reach"] = 200,
					["softness"] = 0.45,
					["toLight"] = nil,
					["strength"] = v395,
					["toLight"] = function() -- name: toLight
						return Vector3.new(0, 1, 0)
					end
				},
				["hit"] = v394
			})
			local v396 = v394.Position
			local v397 = tostring(v396)
			local v398 = v395 * 25
			local v399 = math.floor(v398)
			local v400 = v397 .. tostring(v399)
			table.insert(v371, v400)
		end
		if p351.character then
			for _, v401 in ipairs(v354) do
				local v402 = v401.Position
				local v403 = v401.CFrame.LookVector
				local v404 = string.format
				local v405 = v402.X
				local v406 = v402.Y
				local v407 = v402.Z
				local v408 = v403.X
				local v409 = v403.Z
				table.insert(v371, v404("%.1f,%.1f,%.1f,%.1f,%.1f", v405, v406, v407, v408, v409))
			end
		else
			local v410 = p351.key.CFrame
			local v411 = tostring(v410)
			local v412 = p351.key.Size
			local v413 = v411 .. tostring(v412)
			table.insert(v371, v413)
		end
		local v414 = table.concat(v371, "|")
		if p351.signature ~= v414 then
			p351.signature = v414
			local v415 = p351.slots or {}
			local v416 = {}
			for _, v417 in ipairs(v370) do
				local v418 = v415[v417.key] or (table.remove(p350.pool) or p350:createSlot())
				v415[v417.key] = nil
				if not v418 then
					continue
				end
				if p350:paint(v418, v354, v417.hit, v417.cast.toLight, v417.cast.reach, v417.cast.strength, v417.cast.softness) then
					v416[v417.key] = v418
				else
					p350:recycle(v418)
				end
			end
			for _, v419 in pairs(v415) do
				p350:recycle(v419)
			end
			p351.slots = v416
		end
	end
end
function v_u_4.step(p420, p421, p422) -- name: step
	-- upvalues: (copy) v_u_2
	if p420.folder.Parent ~= workspace then
		return false
	end
	local v423 = v_u_2:GetSunDirection()
	local v424 = (v423.Y - 0.05) * 5
	local v425 = math.clamp(v424, 0, 1) * 0.4
	if not p420.wanted then
		for _, v426 in pairs(p420.highlights) do
			v426:Destroy()
		end
		local v427 = p420.highlights
		table.clear(v427)
		for _, v428 in pairs(p420.entries) do
			p420:release(v428)
		end
		return true
	end
	p420.lights = p422
	for v429, v430 in pairs(p420.highlights) do
		if v429:IsDescendantOf(workspace) then
			continue
		end
		v430:Destroy()
		p420.highlights[v429] = nil
	end
	local v431 = os.clock()
	if p420.nextSelect <= v431 then
		p420.nextSelect = v431 + 0.5
		p420:select(p421)
	end
	for _, v432 in ipairs(p420.queue) do
		if not v432.character or v432.nextUpdate > v431 then
			continue
		end
		v432.nextUpdate = v431 + 0.06666666666666667
		p420:draw(v432, v423, v425)
		if os.clock() - v431 <= 0.003 then
			continue
		end
		return true
	end
	local v433 = #p420.queue
	for _ = 1, math.min(4, v433) do
		if os.clock() - v431 > 0.003 then
			break
		end
		p420.cursor = p420.cursor % v433 + 1
		local v434 = p420.queue[p420.cursor]
		if v434.character then
			continue
		end
		p420:draw(v434, v423, v425)
	end
	return true
end
return v_u_4