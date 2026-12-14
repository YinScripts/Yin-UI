
local v_u_1 = game:GetService("AssetService")
local v_u_2 = game:GetService("Players")
local v_u_3 = game:GetService("Lighting")
local v_u_4 = OverlapParams.new()
v_u_4.MaxParts = 400
local v_u_5 = {
	[Enum.Material.Metal] = 0.3,
	[Enum.Material.DiamondPlate] = 0.22,
	[Enum.Material.CorrodedMetal] = 0.12,
	[Enum.Material.Foil] = 0.4,
	[Enum.Material.Glass] = 0.3,
	[Enum.Material.Ice] = 0.3
}
local v_u_6 = {}
local function v_u_17(p7, p8) -- name: decalFrame
	local v9 = Vector3.FromNormalId(p8)
	local v10 = p8 == Enum.NormalId.Top and Vector3.new(-0, -0, -1) or (p8 == Enum.NormalId.Bottom and Vector3.new(0, 0, 1) or Vector3.new(0, 1, 0))
	local v11 = p7.CFrame
	local v12 = p7.Size / 2
	local v13 = v10:Cross(v9)
	local v14 = {
		["normal"] = v11:VectorToWorldSpace(v9),
		["center"] = v11:PointToWorldSpace(v9 * v12),
		["right"] = v11:VectorToWorldSpace(v13),
		["up"] = v11:VectorToWorldSpace(v10)
	}
	local v15 = v13:Dot(p7.Size)
	v14.width = math.abs(v15)
	local v16 = v10:Dot(p7.Size)
	v14.height = math.abs(v16)
	return v14
end
local v_u_18 = {}
v_u_18.__index = v_u_18
function v_u_18.new() -- name: new
	-- upvalues: (copy) v_u_18
	local v19 = Instance.new("Folder")
	v19.Name = "SMFXReflections"
	v19.Archivable = false
	v19.Parent = workspace
	local v20 = {
		["folder"] = nil,
		["slots"] = nil,
		["ballSlots"] = nil,
		["balls"] = nil,
		["surfaces"] = nil,
		["channels"] = nil,
		["temp"] = nil,
		["pixels"] = nil,
		["nextSelect"] = 0,
		["nextDraw"] = 0,
		["failed"] = false,
		["folder"] = v19,
		["slots"] = {},
		["ballSlots"] = {},
		["balls"] = {},
		["surfaces"] = {},
		["channels"] = {
			table.create(4096, 0),
			table.create(4096, 0),
			table.create(4096, 0),
			table.create(4096, 0)
		},
		["temp"] = table.create(4096, 0),
		["pixels"] = buffer.create(16384)
	}
	local v21 = v_u_18
	return setmetatable(v20, v21)
end
function v_u_18.destroy(p22) -- name: destroy
	for _, v23 in ipairs(p22.slots) do
		v23.image:Destroy()
		v23.part:Destroy()
	end
	for _, v24 in ipairs(p22.ballSlots) do
		v24.image:Destroy()
		v24.part:Destroy()
	end
	local v25 = p22.ballSlots
	table.clear(v25)
	local v26 = p22.slots
	table.clear(v26)
	p22.folder:Destroy()
end
function v_u_18.slot(p27, p28) -- name: slot
	-- upvalues: (copy) v_u_1
	if p27.slots[p28] then
		return p27.slots[p28]
	end
	local function v29()
		-- upvalues: (ref) v_u_1
		return v_u_1:CreateEditableImage({
			["Size"] = Vector2.new(64, 64)
		})
	end
	local v30, v31 = pcall(v29)
	if not (v30 and v31) then
		if not p27.failed then
			p27.failed = true
			warn("[SMShaders] Unable to allocate a reflection image. " .. tostring(v31 or ""))
		end
		return nil
	end
	local v32 = Instance.new("Part")
	v32.Name = "Reflection"
	v32.Anchored = true
	v32.CanCollide = false
	v32.CanQuery = false
	v32.CanTouch = false
	v32.CastShadow = false
	v32.Transparency = 1
	v32.Archivable = false
	local v33 = Instance.new("SurfaceGui")
	v33.Face = Enum.NormalId.Back
	v33.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	v33.CanvasSize = Vector2.new(256, 256)
	v33.LightInfluence = 0
	local v34 = Instance.new("ImageLabel")
	v34.Size = UDim2.fromScale(1, 1)
	v34.BackgroundTransparency = 1
	v34.ImageContent = Content.fromObject(v31)
	v34.Parent = v33
	v33.Parent = v32
	local v35 = {
		["part"] = v32,
		["image"] = v31
	}
	p27.slots[p28] = v35
	return v35
end
local function v_u_48(p36, p37) -- name: findFace
	local v38 = p36.CFrame
	local v39 = p36.Size / 2
	local v40 = {
		{
			v38.RightVector,
			v39.X,
			v38.UpVector,
			v39.Y,
			v38.LookVector,
			v39.Z
		},
		{
			v38.UpVector,
			v39.Y,
			v38.RightVector,
			v39.X,
			v38.LookVector,
			v39.Z
		},
		{
			v38.LookVector,
			v39.Z,
			v38.RightVector,
			v39.X,
			v38.UpVector,
			v39.Y
		}
	}
	local v41 = 0
	local v42 = nil
	for _, v43 in ipairs(v40) do
		local v44 = (p37 - v38.Position):Dot(v43[1]) >= 0 and 1 or -1
		local v45 = v43[1] * v44
		local v46 = v38.Position + v45 * v43[2]
		local v47 = v43[4] * v43[6]
		if (p37 - v46):Dot(v45) <= 0.1 or v41 >= v47 then
			continue
		end
		v42 = {
			["part"] = p36,
			["normal"] = v45,
			["center"] = v46,
			["u"] = v43[3],
			["halfU"] = v43[4],
			["halfV"] = v43[6]
		}
		v41 = v47
	end
	if v42 then
		v42.v = v42.normal:Cross(v42.u)
	end
	return v42
end
function v_u_18.select(p49, p50) -- name: select
	-- upvalues: (copy) v_u_4, (copy) v_u_5
	local v51 = p50.CFrame.Position
	local v52 = {}
	local v53 = {}
	local v54 = {}
	for _, v55 in ipairs(workspace:GetPartBoundsInRadius(v51, 60, v_u_4)) do
		if v52[v55] or not v55:IsA("Part") then
			continue
		end
		local v56
		if v55.Transparency >= 0.9 then
			v56 = 0
		else
			local v57 = v_u_5[v55.Material] or 0
			if v55.Reflectance > 0 then
				local v58 = 0.2 + v55.Reflectance * 0.6
				v57 = math.max(v57, v58)
			end
			v56 = math.min(v57, 0.75)
		end
		if v56 <= 0 then
			continue
		end
		v52[v55] = true
		local v59 = v55:FindFirstAncestorOfClass("Model")
		if v59 and v59:FindFirstChildOfClass("Humanoid") then
			continue
		end
		local v60 = v55.CFrame:PointToObjectSpace(v51)
		local v61 = v55.Size / 2
		local v62 = v60.X
		local v63 = -v61.X
		local v64 = v61.X
		local v65 = math.clamp(v62, v63, v64)
		local v66 = v60.Y
		local v67 = -v61.Y
		local v68 = v61.Y
		local v69 = math.clamp(v66, v67, v68)
		local v70 = v60.Z
		local v71 = -v61.Z
		local v72 = v61.Z
		local v73 = math.clamp(v70, v71, v72)
		local v74 = {
			["part"] = v55,
			["distance"] = (v60 - Vector3.new(v65, v69, v73)).Magnitude
		}
		if v55.Shape == Enum.PartType.Block then
			table.insert(v53, v74)
		else
			if v55.Shape ~= Enum.PartType.Ball then
				continue
			end
			table.insert(v54, v74)
		end
	end
	local function v77(p75, p76) -- name: byDistance
		return p75.distance < p76.distance
	end
	table.sort(v53, v77)
	table.sort(v54, v77)
	local v78 = p49.surfaces
	table.clear(v78)
	local v79 = p49.balls
	table.clear(v79)
	local v80 = #v53
	for v81 = 1, math.min(5, v80) do
		p49.surfaces[v81] = v53[v81].part
	end
	local v82 = #v54
	for v83 = 1, math.min(3, v82) do
		p49.balls[v83] = v54[v83].part
	end
end
function v_u_18.gather(_, p84) -- name: gather
	-- upvalues: (copy) v_u_2, (copy) v_u_4
	local v_u_85 = p84.CFrame.Position
	local v_u_86 = {}
	local v_u_87 = {}
	local function v92(p88) -- name: add
		-- upvalues: (copy) v_u_87, (copy) v_u_86, (copy) v_u_85
		if not v_u_87[p88] and (p88.Name ~= "HumanoidRootPart" and p88.Transparency < 0.5) then
			v_u_87[p88] = true
			local v89 = v_u_86
			local v90 = {
				["part"] = p88
			}
			local v91 = (p88.Position - v_u_85).Magnitude - p88.Size.Magnitude / 2
			v90.distance = math.max(v91, 0)
			table.insert(v89, v90)
		end
	end
	for _, v93 in ipairs(v_u_2:GetPlayers()) do
		if not v93.Character then
			continue
		end
		for _, v94 in ipairs(v93.Character:GetDescendants()) do
			if not v94:IsA("BasePart") then
				continue
			end
			v92(v94)
		end
	end
	for _, v95 in ipairs(workspace:GetPartBoundsInRadius(v_u_85, 60, v_u_4)) do
		v92(v95)
	end
	table.sort(v_u_86, function(p96, p97)
		return p96.distance < p97.distance
	end)
	for v98 = #v_u_86, 25, -1 do
		v_u_86[v98] = nil
	end
	return v_u_86
end
local function v_u_109(p99) -- name: convexHull
	table.sort(p99, function(p100, p101)
		if p100.X == p101.X then
			return p100.Y < p101.Y
		else
			return p100.X < p101.X
		end
	end)
	local v102 = {}
	for v103 = 1, 2 do
		local v104 = #v102
		for v105 = 1, #p99 do
			local v106 = p99[v103 == 1 and v105 and v105 or #p99 - v105 + 1]
			while #v102 >= v104 + 2 do
				local v107 = v102[#v102 - 1]
				local v108 = v102[#v102]
				if (v108.X - v107.X) * (v106.Y - v107.Y) - (v108.Y - v107.Y) * (v106.X - v107.X) > 0 then
					break
				end
				table.remove(v102)
			end
			table.insert(v102, v106)
		end
		table.remove(v102)
	end
	return v102
end
local function v_u_151(p110, p_u_111, p_u_112) -- name: project
	local v113 = p110.CFrame
	local v114 = p110.Size / 2
	local v_u_115 = (p_u_112 - p_u_111.center):Dot(p_u_111.normal)
	if v_u_115 <= 0.05 then
		return nil
	else
		local v116 = p110:IsA("Part")
		if v116 then
			v116 = p110.Shape == Enum.PartType.Ball
		end
		local v117 = {}
		local v118 = {}
		if v116 then
			if (p110.Position - p_u_111.center):Dot(p_u_111.normal) <= 0 then
				return nil
			end
			local v119 = (p110.Position - p_u_112).Unit
			local v120 = v119.Y
			local v121 = v119:Cross(math.abs(v120) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)).Unit
			local v122 = v114.X
			local v123 = v114.Y
			local v124 = v114.Z
			local v125 = math.min(v122, v123, v124)
			for v126 = 0, 11 do
				local v127 = v126 / 12 * 3.141592653589793 * 2
				v117[v126 + 1] = p110.Position + (v121 * math.cos(v127) + v119:Cross(v121) * math.sin(v127)) * v125
			end
		else
			for v128 = 0, 7 do
				local v129 = v128 + 1
				local v130 = v128 % 2 * 2 - 1
				local v131 = v128 // 2 % 2 * 2 - 1
				local v132 = v128 // 4 * 2 - 1
				v117[v129] = v113:PointToWorldSpace(v114 * Vector3.new(v130, v131, v132))
			end
		end
		for v133, v134 in ipairs(v117) do
			v118[v133] = (v134 - p_u_111.center):Dot(p_u_111.normal)
		end
		local v_u_135 = {}
		local function v144(p136, p137) -- name: add
			-- upvalues: (copy) p_u_111, (copy) p_u_112, (copy) v_u_115, (copy) v_u_135
			local v138 = math.max(p137, 0)
			local v139 = p_u_112 + (p136 - p_u_111.normal * (2 * v138) - p_u_112) * (v_u_115 / (v_u_115 + v138)) - p_u_111.center
			local v140 = v_u_135
			local v141 = Vector2.new
			local v142 = v139:Dot(p_u_111.u)
			local v143 = p_u_111.v
			table.insert(v140, v141(v142, v139:Dot(v143)))
		end
		for v145, v146 in ipairs(v117) do
			if v118[v145] < 0 then
				continue
			end
			v144(v146, v118[v145])
		end
		if not v116 then
			for v147 = 0, 7 do
				for _, v148 in ipairs({ 1, 2, 4 }) do
					if bit32.band(v147, v148) ~= 0 then
						continue
					end
					local v149 = v118[v147 + 1]
					local v150 = v118[v147 + v148 + 1]
					if v149 < 0 == (v150 < 0) then
						continue
					end
					v144(v117[v147 + 1]:Lerp(v117[v147 + v148 + 1], v149 / (v149 - v150)), 0)
				end
			end
		end
		if #v_u_135 < 3 then
			return nil
		else
			return v_u_135
		end
	end
end
local function v_u_161(p152, p153, p154, p155) -- name: blur
	for v156 = 0, 63 do
		local v157 = v156 * p155 + 1
		for v158 = 0, 63 do
			local v159 = v157 + v158 * p154
			local v160 = p152[v159] * 2
			if v158 >= 1 then
				v160 = v160 + p152[v159 - p154]
			end
			if v158 < 63 then
				v160 = v160 + p152[v159 + p154]
			end
			p153[v159] = v160 / 4
		end
	end
end
function v_u_18.decals(p162, p163, p164, p165, p166, p167, p168, p169, p170) -- name: decals
	-- upvalues: (copy) v_u_6, (copy) v_u_1, (copy) v_u_17
	local v171 = p162.channels
	local v172, v173, v174, v175 = table.unpack(v171)
	for _, v176 in ipairs(p163) do
		for _, v177 in ipairs(v176:GetChildren()) do
			if v177.ClassName ~= "Decal" or (v177.Transparency >= 1 or v177.Texture == "") then
				continue
			end
			local v_u_178 = v177.Texture
			local v179
			if v_u_6[v_u_178] == nil then
				v_u_6[v_u_178] = false
				task.spawn(function()
					-- upvalues: (ref) v_u_1, (copy) v_u_178, (ref) v_u_6
					local function v190()
						-- upvalues: (ref) v_u_1, (ref) v_u_178
						local v180 = v_u_1:CreateEditableImageAsync(Content.fromUri(v_u_178))
						local v181 = v180.Size
						local v182 = v180:ReadPixelsBuffer(Vector2.zero, v181)
						local v183 = buffer.create(16384)
						for v184 = 0, 63 do
							local v185 = v184 / 64 * v181.Y
							local v186 = math.floor(v185)
							for v187 = 0, 63 do
								local v188 = v187 / 64 * v181.X
								local v189 = math.floor(v188)
								buffer.copy(v183, (v184 * 64 + v187) * 4, v182, (v186 * v181.X + v189) * 4, 4)
							end
						end
						v180:Destroy()
						return v183
					end
					local v191, v192 = pcall(v190)
					if v191 then
						v_u_6[v_u_178] = v192
					else
						warn("[SMShaders] A decal could not be read for reflections: " .. tostring(v192))
					end
				end)
				v179 = false
			else
				v179 = v_u_6[v_u_178]
			end
			local v193
			if v179 then
				v193 = v_u_17(v176, v177.Face)
			else
				v193 = v179
			end
			if not v193 then
				continue
			end
			local v194 = p166 * (1 - v177.Transparency) / 255
			local v195 = v177.Color3
			for v196 = 0, 63 do
				local v197 = p168 - (v196 + 0.5) / 64 * p170
				for v198 = 0, 63 do
					local v199 = p167 + (v198 + 0.5) / 64 * p169
					local v200 = p164.center + p164.u * v199 + p164.v * v197
					local v201 = v200 - p165
					local v202 = v201 - p164.normal * (2 * v201:Dot(p164.normal))
					local v203 = v202:Dot(v193.normal)
					if v203 >= -0.001 then
						continue
					end
					local v204 = (v193.center - v200):Dot(v193.normal) / v203
					if v204 <= 0 then
						continue
					end
					local v205 = v200 + v202 * v204 - v193.center
					local v206 = v205:Dot(v193.right) / v193.width + 0.5
					local v207 = 0.5 - v205:Dot(v193.up) / v193.height
					if v206 < 0 or (v206 >= 1 or (v207 < 0 or v207 >= 1)) then
						continue
					end
					local v208 = v207 * 64
					local v209 = math.floor(v208) * 64
					local v210 = v206 * 64
					local v211 = (v209 + math.floor(v210)) * 4
					local v212 = v211 + 3
					local v213 = buffer.readu8(v179, v212) * v194
					local v214 = v196 * 64 + v198 + 1
					local v215 = 1 - v213
					v172[v214] = v172[v214] * v215 + buffer.readu8(v179, v211) / 255 * v195.R * v213
					local v216 = v173[v214] * v215
					local v217 = v211 + 1
					v173[v214] = v216 + buffer.readu8(v179, v217) / 255 * v195.G * v213
					local v218 = v174[v214] * v215
					local v219 = v211 + 2
					v174[v214] = v218 + buffer.readu8(v179, v219) / 255 * v195.B * v213
					v175[v214] = v175[v214] * v215 + v213
				end
			end
		end
	end
end
function v_u_18.draw(p220, p221, p222, p223, p224) -- name: draw
	-- upvalues: (copy) v_u_48, (copy) v_u_5, (copy) v_u_151, (copy) v_u_3, (copy) v_u_109, (copy) v_u_161
	local v225 = p221.CFrame.Position
	local v226 = v_u_48(p222, v225)
	local v227
	if p222.Transparency >= 0.9 then
		v227 = 0
	else
		local v228 = v_u_5[p222.Material] or 0
		if p222.Reflectance > 0 then
			local v229 = 0.2 + p222.Reflectance * 0.6
			v228 = math.max(v228, v229)
		end
		v227 = math.min(v228, 0.75)
	end
	if not v226 or (v227 <= 0 or p222.Shape ~= Enum.PartType.Block) then
		return false
	end
	local v230 = (v225 - v226.center):Dot(v226.normal)
	local v231 = {}
	local v232 = (1 / 0)
	local v233 = (-1 / 0)
	local v234 = (1 / 0)
	local v235 = (-1 / 0)
	local v236 = {}
	for v237 = #p224, 1, -1 do
		local v238 = p224[v237].part
		local v239
		if v238 == p222 then
			v239 = false
		else
			v239 = v_u_151(v238, v226, v225)
		end
		if not v239 then
			continue
		end
		local v240 = (1 / 0)
		local v241 = (-1 / 0)
		local v242 = (1 / 0)
		local v243 = (-1 / 0)
		for _, v244 in ipairs(v239) do
			local v245 = v244.X
			v240 = math.min(v240, v245)
			local v246 = v244.X
			v241 = math.max(v241, v246)
			local v247 = v244.Y
			v242 = math.min(v242, v247)
			local v248 = v244.Y
			v243 = math.max(v243, v248)
		end
		if -v226.halfU >= v241 or (v240 >= v226.halfU or (-v226.halfV >= v243 or v242 >= v226.halfV)) then
			break
		end
		v232 = math.min(v232, v240)
		v233 = math.max(v233, v241)
		v234 = math.min(v234, v242)
		v235 = math.max(v235, v243)
		local v249 = v238.Material == Enum.Material.Neon
		table.insert(v231, v238)
		local v250 = {
			["points"] = v239,
			["color"] = v238.Color
		}
		local v251
		if v249 then
			local v252 = v227 * 2
			v251 = math.min(v252, 1) or v227
		else
			v251 = v227
		end
		v250.alpha = v251
		table.insert(v236, v250)
	end
	local v253 = v_u_3:GetSunDirection()
	local v254 = v253:Dot(v226.normal)
	if v253.Y > 0 and (v254 > 0.05 and v230 > 0.05) then
		local v255 = RaycastParams.new()
		v255.FilterType = Enum.RaycastFilterType.Exclude
		v255.FilterDescendantsInstances = { p220.folder, p222 }
		local v256 = workspace:Raycast(v226.center + v226.normal * 0.3, v253 * 500, v255)
		if not v256 or v256.Instance.Transparency >= 0.5 then
			local v257 = v230 / v254
			local v258 = v225 + (v253 - v226.normal * (2 * v254)) * v257 - v226.center
			local v259 = v258:Dot(v226.u)
			local v260 = v258:Dot(v226.v)
			local v261 = v257 * 0.07
			local v262 = math.clamp(v261, 0.3, 6)
			if -v226.halfU - v262 < v259 and (v259 < v226.halfU + v262 and (-v226.halfV - v262 < v260 and v260 < v226.halfV + v262)) then
				local v263 = {}
				for v264 = 0, 9 do
					local v265 = v264 / 10 * 3.141592653589793 * 2
					local v266 = Vector2.new
					local v267 = v259 + math.cos(v265) * v262
					local v268 = v260 + math.sin(v265) * v262
					table.insert(v263, v266(v267, v268))
				end
				local v269 = v259 - v262
				v232 = math.min(v232, v269)
				local v270 = v259 + v262
				v233 = math.max(v233, v270)
				local v271 = v260 - v262
				v234 = math.min(v234, v271)
				local v272 = v260 + v262
				v235 = math.max(v235, v272)
				local v273 = {
					["points"] = v263,
					["color"] = Color3.new(1, 1, 1)
				}
				local v274 = v227 * 2.2
				v273.alpha = math.min(v274, 0.9)
				table.insert(v236, v273)
			end
		end
	end
	if #v236 == 0 then
		p223.signature = nil
		return false
	end
	local v275 = {}
	local v276 = tostring(p222)
	local v277 = p222.CFrame
	local v278 = tostring(v277)
	local v279 = p222.Size
	__set_list(v275, 1, {v276, v278, tostring(v279), v227})
	for _, v280 in ipairs(v236) do
		local v281 = v280.color
		local v282 = tostring(v281)
		table.insert(v275, v282)
		for _, v283 in ipairs(v280.points) do
			local v284 = v283.X * 8
			local v285 = math.floor(v284)
			table.insert(v275, v285)
			local v286 = v283.Y * 8
			local v287 = math.floor(v286)
			table.insert(v275, v287)
		end
	end
	local v288 = table.concat(v275, ",")
	if p223.signature == v288 and p223.part.Parent == p220.folder then
		return true
	end
	p223.signature = v288
	local v289 = v232 - 0.3
	local v290 = -v226.halfU
	local v291 = math.max(v289, v290)
	local v292 = v233 + 0.3
	local v293 = v226.halfU
	local v294 = math.min(v292, v293)
	local v295 = v234 - 0.3
	local v296 = -v226.halfV
	local v297 = math.max(v295, v296)
	local v298 = v235 + 0.3
	local v299 = v226.halfV
	local v300 = math.min(v298, v299)
	local v301 = v294 - v291
	local v302 = v300 - v297
	if v301 < 0.05 or v302 < 0.05 then
		return false
	end
	local v303 = p220.channels
	local v304, v305, v306, v307 = table.unpack(v303)
	for v308 = 1, 4096 do
		v304[v308] = 0
		v305[v308] = 0
		v306[v308] = 0
		v307[v308] = 0
	end
	for _, v309 in ipairs(v236) do
		local v310 = v309.points
		for v311, v312 in ipairs(v310) do
			v310[v311] = Vector2.new((v312.X - v291) / v301 * 64, (v300 - v312.Y) / v302 * 64)
		end
		local v313 = v_u_109(v310)
		local v314 = v309.alpha
		local v315 = v309.color.R * v314
		local v316 = v309.color.G * v314
		local v317 = v309.color.B * v314
		for v318 = 0, 63 do
			local v319 = v318 + 0.5
			local v320 = (1 / 0)
			local v321 = (-1 / 0)
			for v322, v323 in ipairs(v313) do
				local v324 = v313[v322 % #v313 + 1]
				if (v323.Y > v319 or v319 >= v324.Y) and (v324.Y > v319 or v319 >= v323.Y) then
					continue
				end
				local v325 = v323.X + (v319 - v323.Y) / (v324.Y - v323.Y) * (v324.X - v323.X)
				v320 = math.min(v320, v325)
				v321 = math.max(v321, v325)
			end
			if v320 >= v321 then
				break
			end
			local v326 = v320 + 0.5
			local v327 = math.floor(v326)
			local v328 = math.max(v327, 0)
			local v329 = v321 - 0.5
			local v330 = math.floor(v329)
			for v331 = v328, math.min(v330, 63) do
				local v332 = v318 * 64 + v331 + 1
				v304[v332] = v315
				v305[v332] = v316
				v306[v332] = v317
				v307[v332] = v314
			end
		end
	end
	p220:decals(v231, v226, v225, v227, v291, v300, v301, v302)
	for _, v333 in ipairs(p220.channels) do
		v_u_161(v333, p220.temp, 1, 64)
		v_u_161(p220.temp, v333, 64, 1)
	end
	local v334 = p220.pixels
	for v335 = 1, 4096 do
		local v336 = v307[v335]
		local v337
		if v336 > 0.004 then
			local v338 = 255 / v336
			local v339 = v304[v335] * v338
			local v340 = math.floor(v339)
			local v341 = math.min(v340, 255)
			local v342 = v305[v335] * v338
			local v343 = math.floor(v342)
			local v344 = math.min(v343, 255)
			local v345 = bit32.lshift(v344, 8)
			local v346 = v306[v335] * v338
			local v347 = math.floor(v346)
			local v348 = math.min(v347, 255)
			local v349 = bit32.lshift(v348, 16)
			local v350 = v336 * 255
			local v351 = math.floor(v350)
			local v352 = bit32.lshift(v351, 24)
			v337 = bit32.bor(v341, v345, v349, v352)
		else
			v337 = 0
		end
		local v353 = (v335 - 1) * 4
		buffer.writeu32(v334, v353, v337)
	end
	p223.image:WritePixelsBuffer(Vector2.zero, Vector2.new(64, 64), v334)
	local v354 = v226.center + v226.u * (v291 + v301 / 2) + v226.v * (v297 + v302 / 2) + v226.normal * 0.045
	p223.part.Size = Vector3.new(v301, v302, 0.02)
	p223.part.CFrame = CFrame.fromMatrix(v354, v226.u, v226.v, v226.normal)
	p223.part.Parent = p220.folder
	return true
end
function v_u_18.ballSlot(p355, p356) -- name: ballSlot
	-- upvalues: (copy) v_u_1
	if p355.ballSlots[p356] then
		return p355.ballSlots[p356]
	end
	local function v357()
		-- upvalues: (ref) v_u_1
		return v_u_1:CreateEditableImage({
			["Size"] = Vector2.new(40, 40)
		})
	end
	local v358, v359 = pcall(v357)
	if not (v358 and v359) then
		return nil
	end
	local v360 = Instance.new("Part")
	v360.Name = "BallReflection"
	v360.Anchored = true
	v360.CanCollide = false
	v360.CanQuery = false
	v360.CanTouch = false
	v360.CastShadow = false
	v360.Transparency = 1
	v360.Archivable = false
	local v361 = Instance.new("SurfaceGui")
	v361.Face = Enum.NormalId.Back
	v361.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	v361.CanvasSize = Vector2.new(160, 160)
	v361.LightInfluence = 0
	local v362 = Instance.new("ImageLabel")
	v362.Size = UDim2.fromScale(1, 1)
	v362.BackgroundTransparency = 1
	v362.ImageContent = Content.fromObject(v359)
	v362.Parent = v361
	v361.Parent = v360
	local v363 = {
		["part"] = v360,
		["image"] = v359,
		["pixels"] = buffer.create(6400)
	}
	p355.ballSlots[p356] = v363
	return v363
end
function v_u_18.drawBall(p364, p365, p366, p367) -- name: drawBall
	-- upvalues: (copy) v_u_5, (copy) v_u_3
	local v368
	if p366.Transparency >= 0.9 then
		v368 = 0
	else
		local v369 = v_u_5[p366.Material] or 0
		if p366.Reflectance > 0 then
			local v370 = 0.2 + p366.Reflectance * 0.6
			v369 = math.max(v369, v370)
		end
		v368 = math.min(v369, 0.75)
	end
	local v371 = p365.CFrame.Position
	local v372 = p366.Position
	local v373 = p366.Size.X
	local v374 = p366.Size.Y
	local v375 = p366.Size.Z
	local v376 = math.min(v373, v374, v375) / 2
	local v377 = v371 - v372
	local v378 = v377.Magnitude
	if v368 <= 0 or v378 <= v376 * 1.2 then
		return false
	end
	local v379 = v377 / v378
	local v380 = v379.Y
	local v381 = (math.abs(v380) < 0.99 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)):Cross(v379).Unit
	local v382 = v379:Cross(v381)
	local v383 = p367.part
	local v384 = v376 * 1.9
	local v385 = v376 * 1.9
	v383.Size = Vector3.new(v384, v385, 0.02)
	p367.part.CFrame = CFrame.fromMatrix(v372 + v379 * (v376 + 0.02), v381, v382, v379)
	p367.part.Parent = p364.folder
	local v386 = v_u_3:GetSunDirection()
	local v387 = string.format
	local v388 = v379.X * 20
	local v389 = math.floor(v388)
	local v390 = v379.Y * 20
	local v391 = math.floor(v390)
	local v392 = v379.Z * 20
	local v393 = math.floor(v392)
	local v394 = v386.Y * 20
	local v395 = v387("%d,%d,%d,%d,%.2f", v389, v391, v393, math.floor(v394), v368)
	if p367.signature == v395 and p367.source == p366 then
		return true
	end
	p367.signature = v395
	p367.source = p366
	local v396 = RaycastParams.new()
	v396.FilterType = Enum.RaycastFilterType.Exclude
	v396.FilterDescendantsInstances = { p364.folder, p366 }
	local v397 = workspace:Raycast(v372, Vector3.new(0, -300, 0), v396)
	local v398 = v397 and v397.Instance.Color or Color3.fromRGB(120, 125, 130)
	local v399 = v386.Y * 3 + 0.3
	local v400 = math.clamp(v399, 0.15, 1)
	local v401 = p367.pixels
	for v402 = 0, 39 do
		local v403 = 1 - (v402 + 0.5) / 40 * 2
		for v404 = 0, 39 do
			local v405 = (v404 + 0.5) / 40 * 2 - 1
			local v406 = v405 * v405 + v403 * v403
			local v407
			if v406 < 1 then
				local v408 = 1 - v406
				local v409 = math.sqrt(v408)
				local v410 = v381 * v405 + v382 * v403 + v379 * v409
				local v411 = -v379 - v410 * (2 * (-v379):Dot(v410))
				local v412, v413, v414
				if v411.Y > 0 then
					local v415 = v411.Y
					local v416 = math.sqrt(v415)
					v412 = v416 * -0.38 + 0.75
					v413 = v416 * -0.26 + 0.85
					v414 = v416 * -0.08999999999999997 + 0.95
				else
					local v417 = -v411.Y * 4
					local v418 = math.min(v417, 1)
					v412 = 0.75 + (v398.R - 0.75) * v418
					v413 = 0.85 + (v398.G - 0.85) * v418
					v414 = 0.95 + (v398.B - 0.95) * v418
				end
				local v419
				if v386.Y > 0 then
					local v420 = v411:Dot(v386)
					v419 = math.max(v420, 0) ^ 48 or 0
				else
					v419 = 0
				end
				local v421 = v412 * v400 + v419
				local v422 = math.min(v421, 1)
				local v423 = v413 * v400 + v419
				local v424 = math.min(v423, 1)
				local v425 = v414 * v400 + v419
				local v426 = math.min(v425, 1)
				local v427 = v368 * ((1 - v409) ^ 2 * 1.3 + 0.55)
				local v428 = math.clamp(v427, 0, 0.85)
				local v429 = (1 - math.sqrt(v406)) * 6
				local v430 = v428 * math.clamp(v429, 0, 1)
				local v431 = v422 * 255
				local v432 = math.floor(v431)
				local v433 = v424 * 255
				local v434 = math.floor(v433)
				local v435 = bit32.lshift(v434, 8)
				local v436 = v426 * 255
				local v437 = math.floor(v436)
				local v438 = bit32.lshift(v437, 16)
				local v439 = v430 * 255
				local v440 = math.floor(v439)
				local v441 = bit32.lshift(v440, 24)
				v407 = bit32.bor(v432, v435, v438, v441)
			else
				v407 = 0
			end
			local v442 = (v402 * 40 + v404) * 4
			buffer.writeu32(v401, v442, v407)
		end
	end
	p367.image:WritePixelsBuffer(Vector2.zero, Vector2.new(40, 40), v401)
	return true
end
function v_u_18.step(p443, p444) -- name: step
	if p443.folder.Parent ~= workspace then
		return false
	end
	local v445 = os.clock()
	if p443.nextSelect <= v445 then
		p443.nextSelect = v445 + 0.5
		p443:select(p444)
	end
	if v445 < p443.nextDraw then
		return true
	end
	p443.nextDraw = v445 + 0.08333333333333333
	local v446 = p443:gather(p444)
	for v447 = 1, 5 do
		local v448 = p443.surfaces[v447]
		local v449
		if v448 and v448:IsDescendantOf(workspace) then
			local v450 = p443:slot(v447)
			if v450 == nil then
				v449 = false
			else
				v449 = p443:draw(p444, v448, v450, v446)
			end
		else
			v449 = false
		end
		if v449 or not p443.slots[v447] then
			continue
		end
		p443.slots[v447].part.Parent = nil
	end
	for v451 = 1, 3 do
		local v452 = p443.balls[v451]
		local v453
		if v452 and v452:IsDescendantOf(workspace) then
			local v454 = p443:ballSlot(v451)
			if v454 == nil then
				v453 = false
			else
				v453 = p443:drawBall(p444, v452, v454)
			end
		else
			v453 = false
		end
		if v453 or not p443.ballSlots[v451] then
			continue
		end
		p443.ballSlots[v451].part.Parent = nil
	end
	return true
end
return v_u_18