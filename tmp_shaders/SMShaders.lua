
local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("Lighting")
local v_u_5 = require(script:WaitForChild("SMFXGlowRenderer"))
local v_u_6 = require(script:WaitForChild("SMFXShadows"))
local v_u_7 = require(script:WaitForChild("SMFXReflections"))
local v_u_8 = require(script:WaitForChild("SMFXSurfaceLight"))
local v_u_9 = v1.LocalPlayer
local v_u_10 = v_u_9:WaitForChild("PlayerGui")
local v_u_11 = v2:WaitForChild("SMFX"):WaitForChild("SMShaders")
local v_u_12 = false
local v_u_13 = nil
local v_u_14 = nil
local v_u_15 = nil
local v_u_16 = nil
local v_u_17 = nil
local v_u_18 = nil
local v_u_19 = false
local v_u_20 = nil
local v_u_21 = false
local v_u_22 = nil
local v_u_23 = false
local v_u_24 = {}
local v_u_25 = {}
local v_u_26 = 0
local v_u_27 = {}
local v_u_28 = {}
local v_u_29 = {}
local v_u_30 = {}
local v_u_31 = 1
local v_u_32 = 0
local v_u_33 = 0
local v_u_34 = 0
local v_u_35 = RaycastParams.new()
v_u_35.FilterType = Enum.RaycastFilterType.Exclude
local function v_u_37(p36) -- name: register
	-- upvalues: (ref) v_u_15, (copy) v_u_24
	if v_u_15 and p36:IsDescendantOf(v_u_15) then
		return
	elseif p36:IsA("PointLight") or p36:IsA("SurfaceLight") then
		v_u_24[p36] = "light"
		return
	elseif p36:IsA("BasePart") and p36.Material == Enum.Material.Neon then
		v_u_24[p36] = "neon"
	elseif v_u_24[p36] then
		v_u_24[p36] = nil
	end
end
local function v_u_43(p38) -- name: scan
	-- upvalues: (ref) v_u_31, (ref) v_u_30, (ref) v_u_32, (copy) v_u_37
	if v_u_31 > #v_u_30 then
		if p38 < v_u_32 then
			return
		end
		v_u_32 = p38 + 1
		v_u_30 = workspace:GetDescendants()
		v_u_31 = 1
	end
	local v39 = v_u_31 + 400 - 1
	local v40 = #v_u_30
	local v41 = math.min(v39, v40)
	for v42 = v_u_31, v41 do
		v_u_37(v_u_30[v42])
	end
	v_u_31 = v41 + 1
end
local function v_u_61(p44, p45) -- name: describe
	if p44:IsDescendantOf(workspace) then
		if p45 == "neon" then
			if p44.Material ~= Enum.Material.Neon or p44.Transparency >= 0.95 then
				return nil
			end
			local v46 = p44.Size
			local v47 = p44.Position
			local v48 = p44.Color
			local v49 = v46.X
			local v50 = v46.Y
			local v51 = v46.Z
			local v52 = math.min(v49, v50, v51) * 0.8 + 6
			return v47, v48, math.clamp(v52, 6, 16), (1 - p44.Transparency) * 1.7, p44, nil
		else
			if not p44.Enabled or (p44.Brightness <= 0 or p44.Range <= 0) then
				return nil
			end
			local v53 = p44.Parent
			local v54 = nil
			local v55
			if v53:IsA("Attachment") then
				v55 = v53.WorldPosition
				v53 = v53.Parent
			else
				if not v53:IsA("BasePart") then
					return nil
				end
				v55 = v53.Position
				if p44:IsA("SurfaceLight") then
					local v56 = Vector3.FromNormalId(p44.Face)
					v54 = v53.CFrame:VectorToWorldSpace(v56)
					v55 = v53.CFrame:PointToWorldSpace(v56 * (v53.Size / 2 + Vector3.new(0.05, 0.05, 0.05)))
				end
			end
			local v57 = p44.Range * 0.5
			local v58 = math.max(v57, 0.5)
			local v59 = 0.5 + p44.Brightness * 0.35
			local v60 = math.clamp(v59, 0.5, 1.8)
			return v55, p44.Color, v58, v60, v53, v54, p44:IsA("SurfaceLight") and p44.Angle or nil
		end
	else
		return nil
	end
end
local function v_u_67(p62) -- name: getNeonLight
	-- upvalues: (copy) v_u_28, (ref) v_u_15
	local v63 = v_u_28[p62]
	if v63 then
		return v63
	end
	local v64 = Instance.new("Part")
	v64.Name = "NeonLight"
	v64.Size = Vector3.new(0.05, 0.05, 0.05)
	v64.Transparency = 1
	v64.Anchored = true
	v64.CanCollide = false
	v64.CanQuery = false
	v64.CanTouch = false
	v64.CastShadow = false
	local v65 = Instance.new("PointLight")
	v65.Shadows = false
	v65.Parent = v64
	v64.Parent = v_u_15
	local v66 = {
		["part"] = v64,
		["light"] = v65
	}
	v_u_28[p62] = v66
	return v66
end
local function v_u_86(p68) -- name: assignNeon
	-- upvalues: (copy) v_u_29, (copy) v_u_67, (copy) v_u_28
	local v69 = v_u_29
	table.clear(v69)
	local v70 = 0
	for _, v71 in ipairs(p68) do
		if v70 >= 16 or v71.distance > 140 then
			break
		end
		local v72 = v71.object
		if v71.kind ~= "neon" or v72:FindFirstChildWhichIsA("Light", true) then
			continue
		end
		local v73 = v72.Size
		local v74 = v73.X
		local v75
		if v74 < v73.Y then
			v74 = v73.Y
			v75 = Vector3.new(0, 1, 0)
		else
			v75 = Vector3.new(1, 0, 0)
		end
		if v74 < v73.Z then
			v74 = v73.Z
			v75 = Vector3.new(0, 0, 1)
		end
		local v76 = v74 / 12
		local v77 = math.ceil(v76)
		local v78 = math.clamp(v77, 1, 3)
		local v79 = 16 - v70
		local v80 = math.min(v78, v79)
		for v81 = 1, v80 do
			v70 = v70 + 1
			local v82 = v_u_67(v70)
			v82.light.Color = v72.Color
			v82.light.Brightness = 1.5 * (1 - v72.Transparency)
			local v83 = v82.light
			local v84 = 10 + v74 / v80
			v83.Range = math.clamp(v84, 10, 40)
			v82.light.Enabled = true
			v_u_29[v70] = {
				["source"] = v72,
				["offset"] = v75 * (v74 * ((v81 - 0.5) / v80 - 0.5))
			}
		end
	end
	for v85 = v70 + 1, #v_u_28 do
		v_u_28[v85].light.Enabled = false
	end
end
local function v_u_116(p87) -- name: select
	-- upvalues: (copy) v_u_24, (copy) v_u_61, (copy) v_u_25, (copy) v_u_86, (copy) v_u_27, (ref) v_u_14
	local v88 = p87.CFrame.Position
	local v89 = {}
	for v90, v91 in pairs(v_u_24) do
		local v92 = v_u_61(v90, v91)
		if v92 then
			local v93 = (v92 - v88).Magnitude
			if v93 > 220 then
				continue
			end
			table.insert(v89, {
				["object"] = v90,
				["kind"] = v91,
				["distance"] = v93
			})
		else
			if v90:IsDescendantOf(workspace) then
				continue
			end
			v_u_24[v90] = nil
		end
	end
	table.sort(v89, function(p94, p95)
		return p94.distance < p95.distance
	end)
	local v96 = {}
	for _, v97 in ipairs(v_u_25) do
		v96[v97.object] = v97
	end
	local v98 = v_u_25
	table.clear(v98)
	local v99 = #v89
	for v100 = 1, math.min(24, v99) do
		local v101 = v89[v100]
		v_u_25[v100] = v96[v101.object] or {
			["object"] = nil,
			["kind"] = nil,
			["alpha"] = 0,
			["blocked"] = false,
			["object"] = v101.object,
			["kind"] = v101.kind
		}
	end
	v_u_86(v89)
	local v102 = v_u_27
	table.clear(v102)
	local v103 = #v_u_25
	local v104 = {}
	for v105 = 1, math.min(v103, 10) do
		local v106 = v_u_25[v105]
		local v107, _, v108, _, v109 = v_u_61(v106.object, v106.kind)
		if not v107 then
			continue
		end
		for _, v110 in ipairs(workspace:GetPartBoundsInRadius(v107, (math.min(v108, 16)))) do
			if #v104 >= 16 then
				break
			end
			if v_u_27[v110] or (v110 == v109 or (not v110:IsA("Part") or (v110.Shape ~= Enum.PartType.Block or (v110.Transparency >= 0.5 or (v110.Material == Enum.Material.Neon or v110.Parent and v110.Parent:FindFirstChildOfClass("Humanoid")))))) then
				continue
			end
			local v111 = v110.CFrame:PointToObjectSpace(v107)
			local v112 = v110.Size / 2
			local v113 = v111.X
			if math.abs(v113) <= v112.X + 0.6 then
				local v114 = v111.Y
				if math.abs(v114) <= v112.Y + 0.6 then
					local v115 = v111.Z
					if math.abs(v115) <= v112.Z + 0.6 then
						continue
					end
				end
			end
			v_u_27[v110] = true
			table.insert(v104, v110)
		end
	end
	v_u_14.extra = v104
end
local function v_u_123(p117, p118, p119) -- name: isBlocked
	-- upvalues: (ref) v_u_15, (copy) v_u_9, (copy) v_u_35
	local v120 = { v_u_15 }
	if p119 then
		table.insert(v120, p119)
	end
	if v_u_9.Character then
		local v121 = v_u_9.Character
		table.insert(v120, v121)
	end
	v_u_35.FilterDescendantsInstances = v120
	local v122 = workspace:Raycast(p117, p118, v_u_35)
	return v122 ~= nil and (v122.Instance.Transparency < 0.5 and v122.Instance) or nil
end
local function v_u_134(p124, p125) -- name: boxPoints
	local v126 = p124.Size / 2
	if p125 then
		p125 = Vector3.FromNormalId(p125)
	end
	local v127 = {}
	for v128 = -1, 1, 2 do
		for v129 = -1, 1, 2 do
			for v130 = -1, 1, 2 do
				local v131 = Vector3.new(v128, v129, v130)
				if p125 and v131:Dot(p125) <= 0 then
					continue
				end
				local v132 = p124.CFrame
				local v133 = v126 * v131
				table.insert(v127, v132:PointToWorldSpace(v133))
			end
		end
	end
	return v127
end
local function v_u_143(p135, p136, p137) -- name: addSun
	-- upvalues: (copy) v_u_4, (copy) v_u_123, (ref) v_u_26, (ref) v_u_17, (ref) v_u_14
	local v138 = v_u_4:GetSunDirection()
	local v139 = p135.CFrame.Position
	local v140
	if v138.Y > 0 and (p135.CFrame.LookVector:Dot(v138) > 0 and not v_u_123(v139, v138 * 1000, nil)) then
		local v141 = v138.Y * 6
		v140 = math.clamp(v141, 0, 1) * 0.8
	else
		v140 = 0
	end
	v_u_26 = v_u_26 + (v140 - v_u_26) * p136
	v_u_17.Enabled = v138.Y > 0
	if v_u_26 > 0.02 then
		local v142 = {
			["points"] = { v139 + v138 * 1000 },
			["color"] = Color3.new(1, 1, 1),
			["strength"] = v_u_26,
			["radius"] = v_u_14.height * 0.35
		}
		table.insert(p137, v142)
	end
end
local function v_u_190(p144, p145) -- name: collect
	-- upvalues: (copy) v_u_25, (ref) v_u_34, (copy) v_u_143, (copy) v_u_61, (copy) v_u_134, (copy) v_u_123, (copy) v_u_27
	local v146 = p144.CFrame.Position
	local v147 = p145 * 12
	local v148 = math.min(v147, 1)
	local v149 = #v_u_25
	local v150 = {}
	local v151 = {}
	for _ = 1, math.min(6, v149) do
		v_u_34 = v_u_34 % v149 + 1
		v150[v_u_34] = true
	end
	v_u_143(p144, v148, v151)
	for v152, v153 in ipairs(v_u_25) do
		local v154, v155, v156, v157, v158, v159 = v_u_61(v153.object, v153.kind)
		if not v154 then
			continue
		end
		local v160 = { v154 }
		local v161 = nil
		local v162 = nil
		if v153.kind == "neon" then
			if v158:IsA("Part") and v158.Shape == Enum.PartType.Ball then
				local v163 = v158.Size.X
				local v164 = v158.Size.Y
				local v165 = v158.Size.Z
				v161 = math.min(v163, v164, v165) / 2
			else
				v160 = v_u_134(v158)
				local v166 = v158.Size / 2
				local v167 = v158.CFrame:PointToObjectSpace(v146)
				local v168 = v158.CFrame
				local v169 = v167.X
				local v170 = -v166.X
				local v171 = v166.X
				local v172 = math.clamp(v169, v170, v171)
				local v173 = v167.Y
				local v174 = -v166.Y
				local v175 = v166.Y
				local v176 = math.clamp(v173, v174, v175)
				local v177 = v167.Z
				local v178 = -v166.Z
				local v179 = v166.Z
				local v180 = math.clamp(v177, v178, v179)
				v162 = v168:PointToWorldSpace((Vector3.new(v172, v176, v180)))
			end
		elseif v153.object:IsA("SurfaceLight") and v153.object.Parent == v158 then
			v160 = v_u_134(v158, v153.object.Face)
		end
		if v150[v152] then
			v153.blocked = v_u_123(v146, v154 - v146, v158)
		end
		local v181 = (v154 - v146).Magnitude
		local v182 = (220 - v181) / 88
		local v183 = v157 * math.clamp(v182, 0, 1)
		local v184 = v181 / 3
		local v185 = v183 * math.clamp(v184, 0, 1)
		if v159 then
			local v186 = v185 * 1.6
			local v187 = v159:Dot((v146 - v154).Unit) * 1.5
			v185 = v186 * math.clamp(v187, 0.25, 1)
		end
		local v188 = v153.blocked and (v_u_27[v153.blocked] and v185 * 0.9 or 0) or v185
		v153.alpha = v153.alpha + (v188 - v153.alpha) * v148
		if v153.alpha <= 0.02 then
			continue
		end
		local v189 = {
			["points"] = v160,
			["color"] = v155,
			["reach"] = v156,
			["strength"] = v153.alpha,
			["ball"] = v161,
			["closest"] = v162
		}
		table.insert(v151, v189)
	end
	return v151
end
local function v_u_199(p191) -- name: step
	-- upvalues: (ref) v_u_15, (ref) v_u_16, (ref) v_u_17, (copy) v_u_28, (copy) v_u_29, (ref) v_u_33, (copy) v_u_43, (copy) v_u_116, (ref) v_u_14, (copy) v_u_190
	local v_u_192 = workspace.CurrentCamera
	if v_u_192 then
		if v_u_15.Parent ~= v_u_192 or (v_u_16.Parent ~= v_u_192 or v_u_17.Parent ~= v_u_192) then
			v_u_15:Destroy()
			v_u_16:Destroy()
			v_u_17:Destroy()
			local v193 = v_u_28
			table.clear(v193)
			local v194 = v_u_29
			table.clear(v194)
			v_u_15 = Instance.new("Folder")
			v_u_15.Name = "SMShaders"
			v_u_16 = Instance.new("BloomEffect")
			v_u_16.Intensity = 1
			v_u_16.Size = 40
			v_u_16.Threshold = 1.1
			v_u_17 = Instance.new("SunRaysEffect")
			v_u_17.Intensity = 0.08
			v_u_17.Spread = 0.8
			v_u_15.Parent = v_u_192
			v_u_16.Parent = v_u_192
			v_u_17.Parent = v_u_192
			v_u_33 = 0
		end
		local v195 = os.clock()
		v_u_43(v195)
		if v_u_33 <= v195 then
			v_u_33 = v195 + 0.2
			v_u_116(v_u_192)
		end
		for v196, v197 in ipairs(v_u_29) do
			v_u_28[v196].part.CFrame = CFrame.new(v197.source.CFrame:PointToWorldSpace(v197.offset))
		end
		v_u_14:step(v_u_192, p191, function(p198)
			-- upvalues: (ref) v_u_190, (copy) v_u_192
			return v_u_190(v_u_192, p198)
		end)
	end
end
local v_u_200 = {}
local v_u_201 = 0
local function v_u_213() -- name: shadowLights
	-- upvalues: (ref) v_u_201, (ref) v_u_200, (copy) v_u_25, (copy) v_u_61
	local v202 = os.clock()
	if v202 - v_u_201 < 0.066 then
		return v_u_200
	end
	v_u_201 = v202
	local v203 = {}
	for _, v204 in ipairs(v_u_25) do
		local v205, v206, v207, v208, v209, v210, v211 = v_u_61(v204.object, v204.kind)
		if not v205 then
			continue
		end
		local v212 = {
			["object"] = v204.object,
			["position"] = v205,
			["color"] = v206,
			["range"] = v207 * (v204.kind == "neon" and 6 or 2),
			["strength"] = math.min(v208, 1),
			["part"] = v209,
			["dir"] = v210,
			["angle"] = v211
		}
		table.insert(v203, v212)
	end
	v_u_200 = v203
	return v203
end
local function v_u_215() -- name: updateShadows
	-- upvalues: (ref) v_u_18, (copy) v_u_6, (copy) v_u_213
	local v214 = workspace.CurrentCamera
	if v214 then
		if not v_u_18 then
			v_u_18 = v_u_6.new()
		end
		if not v_u_18:step(v214, (v_u_213())) then
			v_u_18:destroy()
			v_u_18 = nil
		end
	end
end
local function v_u_217() -- name: updateReflections
	-- upvalues: (ref) v_u_20, (copy) v_u_7
	local v216 = workspace.CurrentCamera
	if v216 then
		if not v_u_20 then
			v_u_20 = v_u_7.new()
		end
		if not v_u_20:step(v216) then
			v_u_20:destroy()
			v_u_20 = nil
		end
	end
end
local function v_u_219() -- name: updateSurfaceLight
	-- upvalues: (ref) v_u_22, (copy) v_u_8, (copy) v_u_213
	local v218 = workspace.CurrentCamera
	if v218 then
		if not v_u_22 then
			v_u_22 = v_u_8.new()
		end
		if not v_u_22:step(v218, (v_u_213())) then
			v_u_22:destroy()
			v_u_22 = nil
		end
	end
end
local function v_u_225() -- name: stop
	-- upvalues: (ref) v_u_12, (ref) v_u_13, (ref) v_u_14, (ref) v_u_22, (ref) v_u_20, (ref) v_u_18, (ref) v_u_15, (ref) v_u_16, (ref) v_u_17, (copy) v_u_24, (copy) v_u_25, (copy) v_u_28, (copy) v_u_29, (ref) v_u_30, (ref) v_u_31, (ref) v_u_32, (ref) v_u_33, (ref) v_u_34, (ref) v_u_26
	if v_u_12 then
		v_u_12 = false
		if v_u_13 then
			v_u_13:Disconnect()
			v_u_13 = nil
		end
		v_u_14:destroy()
		if v_u_22 then
			v_u_22:destroy()
			v_u_22 = nil
		end
		if v_u_20 then
			v_u_20:destroy()
			v_u_20 = nil
		end
		if v_u_18 then
			v_u_18:destroy()
			v_u_18 = nil
		end
		v_u_15:Destroy()
		v_u_16:Destroy()
		v_u_17:Destroy()
		local v220 = v_u_24
		table.clear(v220)
		local v221 = v_u_25
		table.clear(v221)
		local v222 = v_u_28
		table.clear(v222)
		local v223 = v_u_29
		table.clear(v223)
		local v224 = v_u_30
		table.clear(v224)
		v_u_31 = 1
		v_u_32 = 0
		v_u_33 = 0
		v_u_34 = 0
		v_u_26 = 0
	end
end
local function v240() -- name: refresh
	-- upvalues: (copy) v_u_11, (ref) v_u_12, (ref) v_u_14, (copy) v_u_5, (copy) v_u_10, (ref) v_u_15, (ref) v_u_16, (ref) v_u_17, (ref) v_u_13, (copy) v_u_3, (copy) v_u_199, (copy) v_u_217, (ref) v_u_21, (copy) v_u_219, (ref) v_u_23, (copy) v_u_215, (ref) v_u_19, (copy) v_u_225
	if v_u_11.Value then
		if not v_u_12 then
			v_u_12 = true
			v_u_14 = v_u_5.new(v_u_10)
			v_u_15 = Instance.new("Folder")
			v_u_15.Name = "SMShaders"
			v_u_16 = Instance.new("BloomEffect")
			v_u_16.Intensity = 1
			v_u_16.Size = 40
			v_u_16.Threshold = 1.1
			v_u_17 = Instance.new("SunRaysEffect")
			v_u_17.Intensity = 0.08
			v_u_17.Spread = 0.8
			local v_u_226 = false
			v_u_13 = v_u_3.RenderStepped:Connect(function(p227)
				-- upvalues: (ref) v_u_199, (ref) v_u_226, (ref) v_u_217, (ref) v_u_21, (ref) v_u_219, (ref) v_u_23, (ref) v_u_215, (ref) v_u_19
				local v228 = v_u_199
				local v229, v230 = pcall(v228, p227)
				if not (v229 or v_u_226) then
					v_u_226 = true
					warn("[SMShaders] Frame update failed: " .. tostring(v230))
				end
				local v231 = v_u_217
				local v232, v233 = pcall(v231)
				if not (v232 or v_u_21) then
					v_u_21 = true
					warn("[SMShaders] Reflection update failed: " .. tostring(v233))
				end
				local v234 = v_u_219
				local v235, v236 = pcall(v234)
				if not (v235 or v_u_23) then
					v_u_23 = true
					warn("[SMShaders] Surface light update failed: " .. tostring(v236))
				end
				local v237 = v_u_215
				local v238, v239 = pcall(v237)
				if not (v238 or v_u_19) then
					v_u_19 = true
					warn("[SMShaders] Shadow update failed: " .. tostring(v239))
				end
			end)
		end
	else
		v_u_225()
		return
	end
end
if v_u_11:IsA("BoolValue") then
	v_u_11.Changed:Connect(v240)
	if v_u_11.Value then
		if not v_u_12 then
			v_u_12 = true
			v_u_14 = v_u_5.new(v_u_10)
			v_u_15 = Instance.new("Folder")
			v_u_15.Name = "SMShaders"
			v_u_16 = Instance.new("BloomEffect")
			v_u_16.Intensity = 1
			v_u_16.Size = 40
			v_u_16.Threshold = 1.1
			v_u_17 = Instance.new("SunRaysEffect")
			v_u_17.Intensity = 0.08
			v_u_17.Spread = 0.8
			local v_u_241 = false
			v_u_13 = v_u_3.RenderStepped:Connect(function(p242)
				-- upvalues: (copy) v_u_199, (ref) v_u_241, (copy) v_u_217, (ref) v_u_21, (copy) v_u_219, (ref) v_u_23, (copy) v_u_215, (ref) v_u_19
				local v243 = v_u_199
				local v244, v245 = pcall(v243, p242)
				if not (v244 or v_u_241) then
					v_u_241 = true
					warn("[SMShaders] Frame update failed: " .. tostring(v245))
				end
				local v246 = v_u_217
				local v247, v248 = pcall(v246)
				if not (v247 or v_u_21) then
					v_u_21 = true
					warn("[SMShaders] Reflection update failed: " .. tostring(v248))
				end
				local v249 = v_u_219
				local v250, v251 = pcall(v249)
				if not (v250 or v_u_23) then
					v_u_23 = true
					warn("[SMShaders] Surface light update failed: " .. tostring(v251))
				end
				local v252 = v_u_215
				local v253, v254 = pcall(v252)
				if not (v253 or v_u_19) then
					v_u_19 = true
					warn("[SMShaders] Shadow update failed: " .. tostring(v254))
				end
			end)
		end
	else
		v_u_225()
	end
else
	warn("[SMShaders] ReplicatedStorage.SMFX.SMShaders must be a BoolValue.")
end