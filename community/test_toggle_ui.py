import ctypes
from pathlib import Path

pre=Path("test_client.py").read_text().split("test=r'''",1)[1].split("'''",1)[0].split("local sent={}",1)[0]
source=Path("client.lua").read_text()
test=pre+"\nlocal attach=(function()\n"+source+"\nend)()\n"+r'''
local posts,body,clipboard={},nil,nil
function setclipboard(v) clipboard=v end
local http={JSONEncode=function(_,x)body=x;return "encoded"end,
 JSONDecode=function(_,s) if s=="list" then local a={} for _,p in ipairs(posts) do if p.category=="toggle" then a[#a+1]=p end end return {posts=a} end return {} end}
game={GetService=function(_,s) if s=="Players" then return {LocalPlayer={Name="User",UserId=1}} end return http end}
local page=Instance.new("Frame");page.Parent=Instance.new("Frame")
local installed=0
attach({CreateTab=function()return {Page=page}end},{apiUrl="https://test",request=function(r)
 if r.Method=="POST" then posts[#posts+1]=body;return {StatusCode=201,Body="ok"} end
 return {StatusCode=200,Body="list"}
end,capture=function(category,action)return {kind="toggle",version=1,design={},action=action}end,
 apply=function()installed=installed+1;return true end,
 listBuiltins=function()return {{id="Move::Jump",name="Jump"}}end,
 inspectToggle=function(d)return d end})
local function find(class,text)
 for _,o in ipairs(all)do if not o.dead and o.ClassName==class and (o.Text==text or o.PlaceholderText==text) then return o end end
end
find("TextButton","Categoría: Temas").click()
find("TextButton","Categoría: Configuraciones").click()
local name=find("TextBox","Nombre de la publicación");name.Text="Compartido"
local mode=find("TextButton","Toggle: solo diseño");assert(mode.Visible)
mode.click();find("TextButton","Función: seleccionar").click()
find("TextButton","Publicar").click()
assert(posts[1].data.action.type=="builtin" and posts[1].data.action.id=="Move::Jump")
mode.click()
local code=find("TextBox","Código para compartir (revisar antes de usar)");code.Text="return 42"
find("TextButton","Publicar").click()
assert(posts[2].data.action.type=="code" and posts[2].data.action.code=="return 42")
local view=find("TextButton","Ver código");assert(view);view.click()
local viewer=find("TextBox","Código de la publicación");assert(viewer.Visible and viewer.TextEditable==false and viewer.Text=="return 42")
find("TextButton","Copiar código").click();assert(clipboard=="return 42" and installed==0)
print("OK: publicar función y código, revisar y copiar sin ejecución")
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
