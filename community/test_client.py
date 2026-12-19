import ctypes
from pathlib import Path

source=Path("client.lua").read_text()
test=r'''
local all={}
local methods={}
local objectMeta={}
objectMeta.__index=function(obj,key)
 if key=="MouseButton1Click" then
  local s=rawget(obj,"signal")
  if not s then s={Connect=function(_,fn) obj.click=fn end}; rawset(obj,"signal",s) end
  return s
 end
 return methods[key] or rawget(obj,key)
end
function methods:GetChildren() local r={}; for _,x in ipairs(all) do if x.Parent==self and not x.dead then r[#r+1]=x end end; return r end
function methods:IsA(c) return c=="GuiObject" and (self.ClassName=="Frame" or self.ClassName=="TextLabel" or self.ClassName=="ImageLabel" or self.ClassName=="TextBox" or self.ClassName=="TextButton") end
function methods:Destroy() self.dead=true end
function methods:GetPropertyChangedSignal() return {Connect=function() end} end
Instance={new=function(class) local x=setmetatable({ClassName=class},objectMeta); all[#all+1]=x; return x end}
UDim2={new=function() return {} end,fromOffset=function() return {} end}
UDim={new=function() return {} end}
Color3={fromRGB=function() return {} end}
NumberSequence={new=function(v)return v end};NumberSequenceKeypoint={new=function(...)return {...}end}
Enum={ApplyStrokeMode={Border=1},AutomaticSize={Y=1},SortOrder={LayoutOrder=1},Font={Gotham=1,GothamBold=2},TextXAlignment={Left=1},TextYAlignment={Top=1,Bottom=2},TextTruncate={AtEnd=1},ScaleType={Crop=1}}
task={spawn=function(fn) fn() end}
local sent={}
local item={id="12345678-1234-1234-1234-123456789abc",title="Tema uno",description="Azul",author="User",category="theme",image="123",data={value=1}}
local http={
 JSONEncode=function(_,body) sent.body=body; return "encoded" end,
 JSONDecode=function(_,body) if body=="list" then return {posts={item}} elseif body=="deleted" then return {deleted=true} else return {id="id"} end end
}
local player={Name="User",UserId=123}
game={GetService=function(_,s) if s=="Players" then return {LocalPlayer=player} end if s=="HttpService" then return http end end}
'''
test += "local attach = (function()\n"+source+"\nend)()\n"
test += r'''
local root=Instance.new("Frame")
local parent=Instance.new("Frame")
root.Parent=parent
local window={CreateTab=function(_,es,en) assert(es=="Comu"); return {Page=root} end}
local requests={}
local applied
local opts={apiUrl="https://test",request=function(req)
 requests[#requests+1]=req
 if req.Method=="GET" then return {StatusCode=200,Body="list"} end
 if req.Method=="DELETE" then
  if req.Headers.Authorization=="Bearer clave-prueba" then return {StatusCode=200,Body="deleted"} end
  return {StatusCode=403,Body="denied"}
 end
 return {StatusCode=201,Body="ok"}
end,capture=function(c) return {value=2} end,apply=function(c,v) applied={c,v}; return true end}
local tab=attach(window,opts)
assert(tab and #requests==1 and requests[1].Method=="GET")
local find=function(class,text)
 for _,o in ipairs(all) do if not o.dead and o.ClassName==class and (o.Text==text or o.PlaceholderText==text) then return o end end
end
assert(find("TextLabel","Tema uno"))
assert(find("TextLabel","Tema uno").ZIndex > 8 and find("TextButton","Publicar").ZIndex > 8, "controles deben verse sobre el fondo")
local apply=find("TextButton","Aplicar"); assert(apply and apply.click); apply.click()
assert(applied and applied[1]=="theme" and applied[2].value==1)
local box=find("TextBox","Nombre de la publicación"); assert(box); box.Text="Nuevo"
local publish=find("TextButton","Publicar"); assert(publish and publish.click); publish.click()
assert(#requests==3 and requests[2].Method=="POST" and sent.body.title=="Nuevo")
local category=find("TextButton","Categoría: Temas"); category.click()
assert(category.Text=="Categoría: Configuraciones")
find("TextButton","Administración").click()
local secret=find("TextBox","Clave de administración");secret.Text="clave-prueba"
find("TextButton","Usar clave").click()
assert(secret.Text=="", "la clave no queda en el campo")
local remove
for i=#all,1,-1 do local o=all[i];if not o.dead and o.ClassName=="TextButton" and o.Text=="Eliminar" then remove=o;break end end
assert(remove);local before=#requests;remove.click();assert(#requests==before, "primer toque pide confirmación")
remove.click();assert(requests[before+1].Method=="DELETE" and requests[before+1].Headers.Authorization=="Bearer clave-prueba")
find("TextButton","Administración").click()
print("OK: interfaz, publicación, filtros y administración con transporte simulado")
'''
lib=ctypes.CDLL("liblua5.4.so.0")
lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p]
lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p]
lib.lua_tolstring.restype=ctypes.c_char_p
state=lib.luaL_newstate();lib.luaL_openlibs(state)
rc=lib.luaL_loadstring(state,test.encode())
if rc==0:rc=lib.lua_pcallk(state,0,0,0,0,None)
if rc:raise SystemExit(lib.lua_tolstring(state,-1,None).decode())
