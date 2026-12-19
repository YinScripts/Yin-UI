-- Experimental: loads a pinned test build, without changing the normal loader or cache.
local base = 'https://raw.githubusercontent.com/YinScripts/Yin-UI/6a9e098e3271a60340bf465963d8f23e218b212b/dist/partes/'
local parts, nextIndex, completed, firstError = {}, 1, 0, nil
for _ = 1, 6 do
    task.spawn(function()
        while true do
            local i = nextIndex
            nextIndex = nextIndex + 1
            if i > 46 then break end
            local ok, data = pcall(function() return game:HttpGet(base .. string.format('%03d.txt', i), true) end)
            if ok and type(data) == 'string' and #data > 0 then parts[i] = data else firstError = firstError or ('No se pudo cargar la parte ' .. i) end
            completed = completed + 1
        end
    end)
end
while completed < 46 do task.wait() end
if firstError then error(firstError) end
local compiled, err = loadstring(table.concat(parts), 'Yin UI prueba YouTube')
if not compiled then error(err) end
return compiled()
