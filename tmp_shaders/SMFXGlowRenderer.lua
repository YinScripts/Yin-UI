
local v_u_1 = game:GetService("AssetService")
local v_u_2 = game:GetService("Players")
local v_u_3 = table.create(513, 0)
local v_u_4 = {
	{
		["height"] = 96,
		["rate"] = 0.03333333333333333,
		["budget"] = 100000
	},
	{
		["height"] = 80,
		["rate"] = 0.041666666666666664,
		["budget"] = 65000
	},
	{
		["height"] = 64,
		["rate"] = 0.06666666666666667,
		["budget"] = 40000
	}
}
for v5 = 0, 512 do
	local v6 = 1 - v5 / 512
	v_u_3[v5 + 1] = v6 ^ 1.8 * 0.6 + v6 ^ 7 * 0.4
end
local v_u_7 = {}
v_u_7.__index = v_u_7
function v_u_7.new(p8) -- name: new
	-- upvalues: (copy) v_u_7
	local v9 = v_u_7
	return setmetatable({
		["playerGui"] = nil,
		["level"] = 1,
		["frameTime"] = 0.016666666666666666,
		["levelTimer"] = 0,
		["elapsed"] = 1,
		["width"] = 0,
		["height"] = 0,
		["failed"] = false,
		["playerGui"] = p8
	}, v9)
end
function v_u_7.destroy(p10) -- name: destroy
	if p10.gui then
		p10.gui:Destroy()
		p10.gui = nil
	end
	if p10.image then
		p10.image:Destroy()
		p10.image = nil
	end
	p10.width = 0
	p10.height = 0
end
function v_u_7.buildGui(p11) -- name: buildGui
	local v12 = Instance.new("ScreenGui")
	v12.Name = "SMFXShadersGui"
	v12.IgnoreGuiInset = true
	v12.ScreenInsets = Enum.ScreenInsets.None
	v12.ResetOnSpawn = false
	v12.DisplayOrder = -10
	local v13 = Instance.new("Frame")
	v13.Name = "Canvas"
	v13.Size = UDim2.fromScale(1, 1)
	v13.BackgroundTransparency = 1
	v13.Parent = v12
	local v14 = Instance.new("ImageLabel")
	v14.Name = "Glow"
	v14.Size = UDim2.fromScale(1, 1)
	v14.BackgroundTransparency = 1
	v14.Parent = v13
	v12.Parent = p11.playerGui
	p11.gui = v12
	p11.canvas = v13
	p11.label = v14
end
function v_u_7.resize(p15, p_u_16, p_u_17) -- name: resize
	-- upvalues: (copy) v_u_1
	local function v18()
		-- upvalues: (ref) v_u_1, (copy) p_u_16, (copy) p_u_17
		return v_u_1:CreateEditableImage({
			["Size"] = Vector2.new(p_u_16, p_u_17)
		})
	end
	local v19, v20 = pcall(v18)
	if not (v19 and v20) then
		if not p15.failed then
			p15.failed = true
			warn("[SMShaders] EditableImage is unavailable. Enable Mesh and Image APIs in the experience security settings. " .. tostring(v20 or ""))
		end
		return false
	end
	if p15.image then
		p15.image:Destroy()
	end
	p15.image = v20
	p15.width = p_u_16
	p15.height = p_u_17
	local v21 = p_u_16 * p_u_17
	p15.red = table.create(v21, 0)
	p15.green = table.create(v21, 0)
	p15.blue = table.create(v21, 0)
	p15.pixels = buffer.create(v21 * 4)
	p15.mask = table.create(v21, (1 / 0))
	p15.masked = false
	p15.cover = table.create(v21, 0)
	p15.near = table.create(v21, (1 / 0))
	p15.label.ImageContent = Content.fromObject(v20)
	return true
end
function v_u_7.ensure(p22) -- name: ensure
	-- upvalues: (copy) v_u_4
	if not p22.gui or (p22.gui.Parent ~= p22.playerGui or not p22.label:IsDescendantOf(p22.gui)) then
		if p22.gui then
			p22.gui:Destroy()
		end
		p22:buildGui()
		p22.width = 0
	end
	p22.gui.Enabled = true
	local v23 = p22.canvas.AbsoluteSize
	if p22.failed or (v23.X < 1 or v23.Y < 1) then
		return false
	end
	local v24 = v_u_4[p22.level].height
	local v25 = v24 * v23.X / v23.Y + 0.5
	local v26 = math.floor(v25)
	local v27 = math.clamp(v26, 32, 512)
	return v27 == p22.width and v24 == p22.height and true or p22:resize(v27, v24)
end
function v_u_7.updateLevel(p28, p29) -- name: updateLevel
	-- upvalues: (copy) v_u_4
	p28.frameTime = p28.frameTime + (p29 - p28.frameTime) * 0.05
	p28.levelTimer = p28.levelTimer + p29
	if p28.levelTimer < 3 then
		return
	elseif p28.frameTime > 0.025 and p28.level < #v_u_4 then
		p28.level = p28.level + 1
		p28.levelTimer = 0
	elseif p28.frameTime < 0.01818181818181818 and p28.level > 1 then
		p28.level = p28.level - 1
		p28.levelTimer = 0
	end
end
function v_u_7.project(p30, p31, p32) -- name: project
	local v33 = p31:WorldToScreenPoint(p32)
	local v34 = p30.canvas.AbsolutePosition
	local v35 = p30.canvas.AbsoluteSize
	return (v33.X - v34.X) / v35.X * p30.width, (v33.Y - v34.Y) / v35.Y * p30.height, v33.Z
end
local function v_u_46(p36) -- name: convexHull
	table.sort(p36, function(p37, p38)
		if p37.X == p38.X then
			return p37.Y < p38.Y
		else
			return p37.X < p38.X
		end
	end)
	local v39 = {}
	for v40 = 1, 2 do
		local v41 = #v39
		for v42 = 1, #p36 do
			local v43 = p36[v40 == 1 and v42 and v42 or #p36 - v42 + 1]
			while #v39 >= v41 + 2 do
				local v44 = v39[#v39 - 1]
				local v45 = v39[#v39]
				if (v45.X - v44.X) * (v43.Y - v44.Y) - (v45.Y - v44.Y) * (v43.X - v44.X) > 0 then
					break
				end
				table.remove(v39)
			end
			table.insert(v39, v43)
		end
		table.remove(v39)
	end
	return v39
end
function v_u_7.fill(p47, p48, p49) -- name: fill
	local v50 = (1 / 0)
	local v51 = (-1 / 0)
	for _, v52 in ipairs(p48) do
		local v53 = v52.Y
		v50 = math.min(v50, v53)
		local v54 = v52.Y
		v51 = math.max(v51, v54)
	end
	local v55 = p47.mask
	local v56 = p47.width
	local v57 = math.floor(v50)
	local v58 = math.max(v57, 0)
	local v59 = math.ceil(v51)
	local v60 = p47.height - 1
	for v61 = v58, math.min(v59, v60) do
		local v62 = v61 + 0.5
		local v63 = (1 / 0)
		local v64 = (-1 / 0)
		for v65, v66 in ipairs(p48) do
			local v67 = p48[v65 % #p48 + 1]
			if (v66.Y > v62 or v62 >= v67.Y) and (v67.Y > v62 or v62 >= v66.Y) then
				continue
			end
			local v68 = v66.X + (v62 - v66.Y) / (v67.Y - v66.Y) * (v67.X - v66.X)
			v63 = math.min(v63, v68)
			v64 = math.max(v64, v68)
		end
		local v69 = v63 + 0.5
		local v70 = math.floor(v69)
		local v71 = math.max(v70, 0)
		local v72 = v64 - 0.5
		local v73 = math.floor(v72)
		local v74 = v56 - 1
		for v75 = v71, math.min(v73, v74) do
			local v76 = v61 * v56 + v75 + 1
			if p49 >= v55[v76] then
				continue
			end
			v55[v76] = p49
			p47.masked = true
		end
	end
end
function v_u_7.soften(p77) -- name: soften
	local v78 = p77.width
	local v79 = p77.height
	local v80 = p77.mask
	local v81 = p77.cover
	local v82 = p77.near
	local v83 = p77.box
	local v84 = v83[3] - 1
	local v85 = math.max(v84, 0)
	local v86 = v83[4] + 1
	local v87 = v79 - 1
	for v88 = v85, math.min(v86, v87) do
		local v89 = v83[1] - 1
		local v90 = math.max(v89, 0)
		local v91 = v83[2] + 1
		local v92 = v78 - 1
		for v93 = v90, math.min(v91, v92) do
			local v94 = v88 - 1
			local v95 = math.max(v94, 0)
			local v96 = v88 + 1
			local v97 = v79 - 1
			local v98 = 0
			local v99 = (1 / 0)
			for v100 = v95, math.min(v96, v97) do
				local v101 = v93 - 1
				local v102 = math.max(v101, 0)
				local v103 = v93 + 1
				local v104 = v78 - 1
				for v105 = v102, math.min(v103, v104) do
					local v106 = v80[v100 * v78 + v105 + 1]
					if v106 >= (1 / 0) then
						continue
					end
					v98 = v98 + 1
					v99 = math.min(v99, v106)
				end
			end
			local v107 = v88 * v78 + v93 + 1
			v81[v107] = v98 / 9
			v82[v107] = v99
		end
	end
end
function v_u_7.buildMask(p108, p109) -- name: buildMask
	-- upvalues: (copy) v_u_2
	if p108.masked then
		for v110 = 1, p108.width * p108.height do
			p108.mask[v110] = (1 / 0)
			p108.cover[v110] = 0
			p108.near[v110] = (1 / 0)
		end
		p108.masked = false
	end
	p108.box = {
		p108.width,
		0,
		p108.height,
		0
	}
	for _, v111 in ipairs(v_u_2:GetPlayers()) do
		local v112 = v111.Character
		if not v112 then
			continue
		end
		for _, v113 in ipairs(v112:GetDescendants()) do
			if not v113:IsA("BasePart") or (v113.Name == "HumanoidRootPart" or (v113.Transparency >= 0.9 or v113.LocalTransparencyModifier >= 0.9)) then
				continue
			end
			p108:maskPart(p109, v113)
		end
	end
	for _, v114 in ipairs(p108.extra or {}) do
		if not v114.Parent then
			continue
		end
		p108:maskPart(p109, v114)
	end
	if p108.masked then
		p108:soften()
	end
end
function v_u_7.maskPart(p115, p116, p117) -- name: maskPart
	-- upvalues: (copy) v_u_46
	local v118 = p117.CFrame
	local v119 = p117.Size / 2
	local v120 = p117.Parent:IsA("Accessory")
	local v121 = v120 or p117.Name == "Head"
	if v120 then
		v119 = v119 * 0.7
	end
	local v122 = {}
	for v123 = -1, 1, 2 do
		for v124 = -1, 1, 2 do
			local v125 = Vector3.new(v123, v124, -1) * (v121 and 0.6 or 1)
			table.insert(v122, v125)
			local v126 = Vector3.new(v123, v124, 1) * (v121 and 0.6 or 1)
			table.insert(v122, v126)
		end
	end
	if v121 then
		for _, v127 in ipairs({ Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1) }) do
			table.insert(v122, v127)
			local v128 = -v127
			table.insert(v122, v128)
		end
	end
	local v129 = #v122
	local v130 = table.create(v129)
	local v131 = p115.box
	local v132 = (1 / 0)
	for v133, v134 in ipairs(v122) do
		local v135, v136, v137 = p115:project(p116, v118:PointToWorldSpace(v119 * v134))
		if v137 < 0.5 then
			return
		end
		v130[v133] = Vector2.new(v135, v136)
		v132 = math.min(v132, v137)
		local v138 = math.floor(v135)
		local v139 = v131[1]
		v131[1] = math.clamp(v138, 0, v139)
		local v140 = v131[2]
		local v141 = math.ceil(v135)
		local v142 = p115.width - 1
		local v143 = math.min(v141, v142)
		v131[2] = math.max(v140, v143)
		local v144 = math.floor(v136)
		local v145 = v131[3]
		v131[3] = math.clamp(v144, 0, v145)
		local v146 = v131[4]
		local v147 = math.ceil(v136)
		local v148 = p115.height - 1
		local v149 = math.min(v147, v148)
		v131[4] = math.max(v146, v149)
	end
	p115:fill(v_u_46(v130), (math.max(v132, 0.5)))
end
function v_u_7.shape(p150, p151, p_u_152, p153, p154, p155, p156, p_u_157) -- name: shape
	-- upvalues: (copy) v_u_3
	local v158 = p150.width
	local v_u_159 = #p151
	local v_u_160 = table.create(v_u_159)
	local v161 = (-1 / 0)
	local v162 = (-1 / 0)
	local v163 = (1 / 0)
	local v164 = (1 / 0)
	for v165, v166 in ipairs(p151) do
		local v167 = p151[v165 % v_u_159 + 1]
		local v168 = v167.X - v166.X
		local v169 = v167.Y - v166.Y
		local v170 = v168 * v168 + v169 * v169
		v_u_160[v165] = {
			v166.X,
			v166.Y,
			v168,
			v169,
			v170 > 0.01 and 1 / v170 or 0
		}
		local v171 = v166.X
		v163 = math.min(v163, v171)
		local v172 = v166.X
		v161 = math.max(v161, v172)
		local v173 = v166.Y
		v164 = math.min(v164, v173)
		local v174 = v166.Y
		v162 = math.max(v162, v174)
	end
	local v175 = p_u_152 + p_u_157
	local v176 = v163 - v175
	local v177 = math.floor(v176)
	local v_u_178 = math.max(v177, 0)
	local v179 = v161 + v175
	local v180 = math.ceil(v179)
	local v181 = v158 - 1
	local v182 = math.min(v180, v181)
	local v183 = v164 - v175
	local v184 = math.floor(v183)
	local v185 = math.max(v184, 0)
	local v186 = v162 + v175
	local v187 = math.ceil(v186)
	local v188 = p150.height - 1
	local v189 = math.min(v187, v188)
	if v182 < v_u_178 or v189 < v185 then
		return p155
	end
	local v190 = (v182 - v_u_178 + 1) * (v189 - v185 + 1)
	local v_u_191 = v190 > 5000 and 3 or (v190 > 1200 and 2 or 1)
	local function v_u_212(p192, p193) -- name: sample
		-- upvalues: (copy) v_u_159, (copy) v_u_160, (ref) v_u_3, (copy) p_u_157, (copy) p_u_152
		local v194 = (1 / 0)
		local v195 = false
		local v196 = false
		for v197 = 1, v_u_159 do
			local v198 = v_u_160[v197]
			local v199 = p192 - v198[1]
			local v200 = p193 - v198[2]
			local v201 = v198[3]
			local v202 = v198[4]
			local v203 = v201 * v200 - v202 * v199
			if v203 > 0 then
				v195 = true
			elseif v203 < 0 then
				v196 = true
			end
			local v204 = (v199 * v201 + v200 * v202) * v198[5]
			local v205 = v204 < 0 and 0 or (v204 > 1 and 1 or v204)
			local v206 = v199 - v201 * v205
			local v207 = v200 - v202 * v205
			local v208 = v206 * v206 + v207 * v207
			if v208 >= v194 then
				continue
			end
			v194 = v208
		end
		if v_u_159 > 2 and not (v195 and v196) then
			return v_u_3[1]
		end
		local v209 = (math.sqrt(v194) - p_u_157) / p_u_152
		if v209 >= 1 then
			return 0
		end
		local v210 = v_u_3
		local v211 = math.max(v209, 0) * 512
		return v210[math.floor(v211) + 1]
	end
	local v213 = (v182 - v_u_178) / v_u_191
	local v_u_214 = math.ceil(v213) + 1
	local v215 = v_u_214 + 1
	local v216 = table.create(v215, 0)
	local v217 = v_u_214 + 1
	local v218 = table.create(v217, 0)
	local function v222(p219, p220) -- name: sampleRow
		-- upvalues: (copy) v_u_214, (copy) v_u_212, (ref) v_u_178, (copy) v_u_191
		for v221 = 0, v_u_214 do
			p219[v221 + 1] = v_u_212(v_u_178 + v221 * v_u_191 + 0.5, p220 + 0.5)
		end
	end
	local v223 = p150.red
	local v224 = p150.green
	local v225 = p150.blue
	local v226 = p150.cover
	local v227 = p150.near
	local v228 = p156 - 1.5
	local v229 = p153.R * p154
	local v230 = p153.G * p154
	local v231 = p153.B * p154
	v222(v218, v185)
	for v232 = v185, v189, v_u_191 do
		v222(v216, v232 + v_u_191)
		local v233 = v232 + v_u_191 - 1
		local v234 = v216
		v216 = v218
		v218 = v234
		for v235 = v232, math.min(v233, v189) do
			local v236 = (v235 - v232) / v_u_191
			local v237 = v235 * v158 + 1
			local v238 = v216
			v216 = v218
			v218 = v238
			for v239 = v_u_178, v182 do
				local v240 = v239 - v_u_178
				local v241 = v240 // v_u_191 + 1
				local v242 = v240 % v_u_191 / v_u_191
				local v243 = v218[v241] + (v218[v241 + 1] - v218[v241]) * v242
				local v244 = v243 + (v216[v241] + (v216[v241 + 1] - v216[v241]) * v242 - v243) * v236
				if v244 > 0 then
					local v245 = v237 + v239
					if v227[v245] < v228 then
						v244 = v244 * (1 - v226[v245] * 0.85)
					end
					v223[v245] = v223[v245] + v229 * v244
					v224[v245] = v224[v245] + v230 * v244
					v225[v245] = v225[v245] + v231 * v244
					local v246 = v218
					v218 = v216
					v216 = v246
				else
					local v247 = v218
					v218 = v216
					v216 = v247
				end
				v238 = v216
				v216 = v218
				v218 = v238
			end
			v234 = v216
			v216 = v218
			v218 = v234
		end
	end
	return p155 - v190 // v_u_191
end
function v_u_7.outline(p248, p249, p250) -- name: outline
	-- upvalues: (copy) v_u_46
	local v251 = p249.CFrame
	local v252 = #p250
	local v253 = table.create(v252)
	local v254 = 0
	local v255 = {}
	for v256, v257 in ipairs(p250) do
		v253[v256] = -v251:PointToObjectSpace(v257).Z
		v254 = v254 + v253[v256]
		if v253[v256] < 0.5 then
			continue
		end
		table.insert(v255, v257)
	end
	if #v255 == 0 then
		return nil
	end
	if #v255 < #p250 then
		for v258 = 1, #p250 do
			for v259 = v258 + 1, #p250 do
				local v260 = v253[v258]
				local v261 = v253[v259]
				if v260 < 0.5 == (v261 < 0.5) then
					continue
				end
				local v262 = p250[v258]
				local v263 = p250[v259]
				local v264 = (0.5 - v260) / (v261 - v260)
				table.insert(v255, v262:Lerp(v263, v264))
			end
		end
	end
	local v265 = #v255
	local v266 = table.create(v265)
	for v267, v268 in ipairs(v255) do
		local v269, v270 = p248:project(p249, v268)
		v266[v267] = Vector2.new(v269, v270)
	end
	if #v266 > 2 then
		v266 = v_u_46(v266)
	end
	local v271 = v254 / #p250
	return v266, math.max(v271, 2)
end
function v_u_7.flush(p272) -- name: flush
	local v273 = p272.red
	local v274 = p272.green
	local v275 = p272.blue
	local v276 = p272.pixels
	for v277 = 1, p272.width * p272.height do
		local v278 = v273[v277]
		local v279 = v274[v277]
		local v280 = v275[v277]
		local v281 = math.max(v278, v279, v280)
		local v282 = (v277 - 1) * 4
		if v281 > 0.004 then
			local v283 = -v281 * 1.7
			local v284 = 1 - math.exp(v283)
			local v285 = 255 / v281
			local v286 = v278 * v285
			local v287 = math.floor(v286)
			local v288 = v279 * v285
			local v289 = math.floor(v288)
			local v290 = bit32.lshift(v289, 8)
			local v291 = v280 * v285
			local v292 = math.floor(v291)
			local v293 = bit32.lshift(v292, 16)
			local v294 = v284 * 235
			local v295 = math.floor(v294)
			local v296 = bit32.lshift(v295, 24)
			local v297 = bit32.bor(v287, v290, v293, v296)
			buffer.writeu32(v276, v282, v297)
			v273[v277] = 0
			v274[v277] = 0
			v275[v277] = 0
		else
			buffer.writeu32(v276, v282, 0)
		end
	end
	p272.image:WritePixelsBuffer(Vector2.zero, Vector2.new(p272.width, p272.height), v276)
end
function v_u_7.follow(p298, p299) -- name: follow
	if p298.drawLook then
		local v300 = p299.CFrame
		if p298.masked then
			p298.label.Position = UDim2.new()
			return
		elseif v300.LookVector:Dot(p298.drawLook) < 0.9 then
			p298.label.Position = UDim2.new()
		else
			local v301 = p299:WorldToViewportPoint(v300.Position + p298.drawLook * 100)
			local v302 = p299.ViewportSize
			p298.label.Position = UDim2.fromScale(v301.X / v302.X - 0.5, v301.Y / v302.Y - 0.5)
		end
	else
		return
	end
end
function v_u_7.step(p303, p304, p305, p306) -- name: step
	-- upvalues: (copy) v_u_4
	p303:updateLevel(p305)
	if not p303:ensure() then
		return
	end
	p303.elapsed = p303.elapsed + p305
	local v307 = v_u_4[p303.level]
	if p303.elapsed < v307.rate then
		p303:follow(p304)
		return
	end
	local v308 = p303.elapsed
	p303.elapsed = 0
	local v309 = p304.ViewportSize.Y
	local v310 = p304.FieldOfView
	local v311 = math.rad(v310) / 2
	local v312 = v309 / (math.tan(v311) * 2)
	local v313 = p303.height / p303.canvas.AbsoluteSize.Y
	local v314 = v307.budget
	local v315 = p304.CFrame
	local v316 = p306(v308)
	if #v316 == 0 and p303.empty == p303.image then
		return
	end
	local v317
	if #v316 == 0 then
		v317 = p303.image or nil
	else
		v317 = nil
	end
	p303.empty = v317
	if #v316 > 0 then
		p303:buildMask(p304)
	end
	for _, v318 in ipairs(v316) do
		if v314 <= 0 then
			break
		end
		local v319, v320 = p303:outline(p304, v318.points)
		if not v319 or #v319 <= 0 then
			continue
		end
		if v318.closest then
			local v321 = -v315:PointToObjectSpace(v318.closest).Z
			v320 = math.max(v321, 4)
		end
		local v322 = 1 + (v318.ball or 0) * v312 / v320 * v313
		local v323 = v318.radius or v318.reach * 1 * v312 / v320 * v313
		local v324 = p303.height * 0.8
		local v325 = math.clamp(v323, 3, v324)
		local v326 = v318.color
		local v327 = v318.strength
		local v328 = p303.height
		v314 = p303:shape(v319, v325, v326, v327, v314, v320, (math.min(v322, v328)))
	end
	p303:flush()
	p303.drawLook = v315.LookVector
	p303.label.Position = UDim2.new()
end
return v_u_7