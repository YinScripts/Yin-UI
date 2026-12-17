-- Hydra Script: reune 40 fragmentos fijados a una version concreta.
local BASE = "https://raw.githubusercontent.com/YinScripts/Yin-UI/81513281459693c1fc22eb369651095e892c16bc/hydra/script_v2/partes/"
local TOTAL, WORKERS, MAX_TRIES = 40, 6, 2
local SPECIAL_SIZES = {[1]=4844, [2]=4962, [3]=4823, [4]=4804, [5]=4797, [6]=4829, [7]=4819, [8]=4805, [9]=4831, [10]=4918, [11]=4831, [12]=4924, [13]=4813, [14]=4825, [15]=4831, [16]=4822, [17]=4796, [18]=4801, [19]=4811, [20]=4822, [21]=4812, [22]=4797, [23]=4849, [24]=4891, [25]=4803, [26]=4800, [27]=4837, [28]=4822, [29]=4840, [30]=4799, [31]=4797, [32]=4816, [33]=4892, [34]=4825, [35]=4817, [36]=4815, [37]=4865, [38]=4799, [39]=4814, [40]=3372}
local parts, nextPart, completed, firstError = {}, 1, 0, nil
for _ = 1, WORKERS do
    task.spawn(function()
        while true do
            local i = nextPart
            nextPart = nextPart + 1
            if i > TOTAL then break end
            local url = BASE .. string.format("%03d.txt", i)
            local expected = SPECIAL_SIZES[i] or 4800
            local chunk
            for attempt = 1, MAX_TRIES do
                local ok, result = pcall(function() return game:HttpGet(url, true) end)
                if ok and type(result) == "string" and #result == expected then
                    chunk = result
                    break
                end
                if attempt < MAX_TRIES then task.wait(0.3) end
            end
            if chunk then
                parts[i] = chunk
            else
                firstError = firstError or ("Hydra: fallo al descargar la parte " .. i)
            end
            completed = completed + 1
        end
    end)
end
while completed < TOTAL do task.wait() end
if firstError then error(firstError) end
local compiled, err = loadstring(table.concat(parts), "Hydra Script")
if not compiled then error("Hydra: error al compilar el script: " .. tostring(err)) end
return compiled()

