import ctypes
from pathlib import Path

base=Path("test_client.py").read_text()
pre=base.split("test=r'''",1)[1].split("'''",1)[0].split("local sent={}",1)[0]
source=Path("client.lua").read_text()
test=pre+"\nlocal attach=(function()\n"+source+"\nend)()\n"+r'''
local requests={}
local http={JSONDecode=function(_,body)
 if body=="first" then return {posts={{title="Nuevo",category="theme",data={}}},nextCursor="10"} end
 return {posts={{title="Anterior",category="theme",data={}}}}
end}
game={GetService=function(_,s) if s=="Players" then return {LocalPlayer={Name="U",UserId=1}} end return http end}
local page=Instance.new("Frame"); page.Parent=Instance.new("Frame")
attach({CreateTab=function() return {Page=page} end},{apiUrl="https://test",request=function(r)
 requests[#requests+1]=r
 return {StatusCode=200,Body=r.Url:find("before=10",1,true) and "second" or "first"}
end})
local function find(class,text)
 for _,o in ipairs(all) do if not o.dead and o.ClassName==class and o.Text==text then return o end end
end
local more=assert(find("TextButton","Cargar más"));assert(more.Visible and find("TextLabel","Nuevo"))
more.click()
assert(requests[2].Url:find("before=10",1,true) and find("TextLabel","Anterior"))
assert(find("TextLabel","Nuevo") and not more.Visible,"agrega páginas sin borrar anteriores")
print("OK: paginación agrega publicaciones y oculta el botón al terminar")
'''
lib=ctypes.CDLL("liblua5.4.so.0");lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
state=lib.luaL_newstate();lib.luaL_openlibs(state)
rc=lib.luaL_loadstring(state,test.encode())
if rc==0:rc=lib.lua_pcallk(state,0,0,0,0,None)
if rc:raise SystemExit(lib.lua_tolstring(state,-1,None).decode())
