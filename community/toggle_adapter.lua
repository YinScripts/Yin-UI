-- Los toggles compartidos son datos; el código nunca se ejecuta al importarlos.
return function(host)
    assert(type(host)=="table" and type(host.sanitizeDesign)=="function", "Falta adaptador de diseño")
    local function clean(data)
        if type(data)~="table" or data.kind~="toggle" or data.version~=1 or type(data.action)~="table" then
            return nil, "Toggle incompatible"
        end
        local ok,design=pcall(host.sanitizeDesign,data.design)
        if not ok or type(design)~="table" then return nil, "Diseño inválido" end
        local action=data.action
        if action.type=="visual" then
            return {kind="toggle",version=1,design=design,action={type="visual"}}
        elseif action.type=="builtin" then
            if type(action.id)~="string" or #action.id<1 or #action.id>200 or action.id:find("[%c]") then return nil,"Función inválida" end
            return {kind="toggle",version=1,design=design,action={type="builtin",id=action.id}}
        elseif action.type=="code" then
            if type(action.code)~="string" or #action.code<1 or #action.code>8000 or action.code:find("%z") then return nil,"Código inválido" end
            return {kind="toggle",version=1,design=design,action={type="code",code=action.code}}
        end
        return nil,"Función desconocida"
    end
    local adapter={}
    function adapter.capture(action)
        if type(host.captureDesign)~="function" then return nil,"Diseño no disponible" end
        local ok,design=pcall(host.captureDesign)
        if not ok then return nil,"No se pudo leer el diseño" end
        return clean({kind="toggle",version=1,design=design,action=action})
    end
    function adapter.inspect(data)
        return clean(data)
    end
    function adapter.apply(data,title)
        local value,err=clean(data)
        if not value then return false,err end
        if value.action.type=="code" then return false,"Revisá y copiá el código antes de usarlo" end
        if value.action.type=="builtin" and (type(host.hasBuiltin)~="function" or not host.hasBuiltin(value.action.id)) then
            return false,"Esta función no está disponible"
        end
        if type(host.applyDesign)~="function" then return false,"Diseño no disponible" end
        local ok,result=pcall(host.applyDesign,value.design,value.action,title)
        if not ok or result~=true then return false,"No se pudo instalar" end
        return true
    end
    return adapter
end
