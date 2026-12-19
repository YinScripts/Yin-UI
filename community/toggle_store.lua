-- Solo guarda referencias a funciones existentes; nunca guarda ni ejecuta código.
return function(host)
    assert(type(host)=="table" and type(host.load)=="function" and type(host.save)=="function" and type(host.create)=="function")
    local ok,loaded,items=pcall(host.load)
    local writable=ok and loaded==true and type(items)=="table"
    local records,created={},{}
    local function valid(id,title)
        return type(id)=="string" and #id>0 and #id<=200 and not id:find("[%c]")
            and type(title)=="string" and #title>0 and #title<=60 and not title:find("[%c]")
    end
    local function same(a,id,title) return a.id==id and a.title==title end
    local function key(id,title) return id.."\0"..title end
    if writable then
        if #items>100 then writable=false end
        for k in pairs(items) do
            if type(k)~="number" or k%1~=0 or k<1 or k>#items then writable=false;break end
        end
        local seen,titles={},{}
        for _,v in ipairs(items) do
            if type(v)~="table" or not valid(v.id,v.title) or seen[key(v.id,v.title)] or titles[v.title] then writable=false;break end
            seen[key(v.id,v.title)]=true;titles[v.title]=true;records[#records+1]={id=v.id,title=v.title}
        end
    end
    if not writable then records={} end
    local function save()
        if not writable then return false end
        local okSave,result=pcall(host.save,records)
        return okSave and result==true
    end
    local store={}
    function store.restore()
        if not writable then return end
        for _,item in ipairs(records) do
            local k=key(item.id,item.title)
            if not created[k] then
                created[k]=true
                local made,result=pcall(host.create,item.id,item.title)
                if not made or result~=true then created[k]=nil end
            end
        end
    end
    function store.install(id,title)
        if not writable or not valid(id,title) then return false end
        for _,item in ipairs(records) do
            if same(item,id,title) then store.restore();return created[key(id,title)]==true end
            if item.title==title then return false end
        end
        if #records>=100 then return false end
        records[#records+1]={id=id,title=title}
        if not save() then table.remove(records);return false end
        store.restore()
        if not created[key(id,title)] then
            table.remove(records);save();return false
        end
        return true
    end
    function store.forget(id,title)
        if not writable then return false end
        for i,item in ipairs(records) do
            if same(item,id,title) then
                table.remove(records,i)
                if not save() then table.insert(records,i,item);return false end
                return true
            end
        end
        return false
    end
    return store
end
