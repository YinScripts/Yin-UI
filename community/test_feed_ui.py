import ctypes
from pathlib import Path
pre=Path("test_client.py").read_text().split("test=r'''",1)[1].split("'''",1)[0].split("local sent={}",1)[0]
src=Path("client.lua").read_text()
test=pre+"\nlocal attach=(function()\n"+src+"\nend)()\n"+r'''
local requests={};local http={JSONDecode=function()return {posts={}}end}
game={GetService=function(_,s)if s=="Players" then return {LocalPlayer={Name="U",UserId=1}} end return http end}
local page=Instance.new("Frame");page.Parent=Instance.new("Frame");page.Visible=true
attach({CreateTab=function()return {Page=page}end},{apiUrl="https://test",request=function(r)requests[#requests+1]=r;return {StatusCode=200,Body="ok"}end})
local function find(cls,text)for _,o in ipairs(all)do if not o.dead and o.ClassName==cls and (o.Text==text or o.PlaceholderText==text)then return o end end end
local input=assert(find("TextBox","Nombre de la publicación"));assert(input.Visible==false)
assert(requests[1].Url=="https://test/posts")
find("TextButton","+").click();assert(input.Visible==true)
find("TextButton","Volver al feed").click();assert(input.Visible==false)
find("TextButton","Otros").click();assert(requests[#requests].Url:find("category=other",1,true))
find("TextButton","Temas").click();assert(requests[#requests].Url:find("category=theme",1,true))
print("OK: feed inicial, barra, formulario y filtros")
'''
lib=ctypes.CDLL("liblua5.4.so.0");lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
s=lib.luaL_newstate();lib.luaL_openlibs(s);rc=lib.luaL_loadstring(s,test.encode())
if rc==0:rc=lib.lua_pcallk(s,0,0,0,0,None)
if rc:raise SystemExit(lib.lua_tolstring(s,-1,None).decode())
