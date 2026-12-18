-- Confirma escritura y lectura; conserva una copia previa antes de reemplazarla.
-- Las funciones se inyectan desde Yin-UI para poder comprobar su disponibilidad.
return function(io)
    assert(type(io) == "table" and type(io.path) == "string", "Falta ruta")
    for _, key in ipairs({"encode", "read", "write", "exists", "snapshot"}) do
        assert(type(io[key]) == "function", "Falta función: " .. key)
    end
    local path = io.path
    local backup = path .. ".comunidad.bak"
    local function read(pathname)
        local ok, value = pcall(io.read, pathname)
        if ok and type(value) == "string" then return value end
        return nil
    end
    local function writeChecked(pathname, value)
        local ok = pcall(io.write, pathname, value)
        return ok and read(pathname) == value
    end
    return function()
        local encoded, data = pcall(function() return io.encode(io.snapshot()) end)
        if not encoded or type(data) ~= "string" or data == "" then return false end
        local checked, present = pcall(io.exists, path)
        if not checked or type(present) ~= "boolean" then return false end
        local previous
        if present then
            previous = read(path)
            if not previous or not writeChecked(backup, previous) then return false end
        end
        if writeChecked(path, data) then return true end
        if previous then writeChecked(path, previous) end
        return false
    end
end
