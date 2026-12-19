import ctypes
from pathlib import Path
base=Path("test_client.py").read_text()
pre=base.split("test=r'''",1)[1].split("'''",1)[0]
# Usar la misma emulación de instancias que la prueba de la interfaz.
pre=pre.split("local sent={}",1)[0]
client=Path("client.lua").read_text()
theme=Path("theme_adapter.lua").read_text()
images=Path("github_images.lua").read_text()
bridge=Path("yinui_bridge.lua").read_text()
config=Path("config_adapter.lua").read_text()
test=pre
test += "\nlocal attach=(function()\n"+client+"\nend)()\n"
test += "\nlocal makeTheme=(function()\n"+theme+"\nend)()\n"
test += "\nlocal makeImage=(function()\n"+images+"\nend)()\n"
test += "\nlocal attachBridge=(function()\n"+bridge+"\nend)()\n"
test += "\nlocal makeConfig=(function()\n"+config+"\nend)()\n"
test += r'''
local current, records, requests = nil, {}, {}
local disk={}
function isfile(p) return disk[p]~=nil end
function readfile(p) return assert(disk[p]) end
function writefile(p,v) disk[p]=v end
function isfolder() return true end
function makefolder() end
function getcustomasset(p) assert(disk[p]); return "asset:"..p end
local png=string.char(137).."PNG\r\n"..string.char(26).."\n".."12345678"
local http={
 JSONEncode=function(_,x) current=x;return "encoded" end,
 JSONDecode=function(_,s) if s=="list" then return {posts=records} end;return {id="ok"} end
}
game={GetService=function(_,s)
 if s=="Players" then return {LocalPlayer={Name="User",UserId=123}} end
 if s=="HttpService" then return http end
end}
local colors={}
for _,k in ipairs({"Background","Secondary","AccentOff","Text","TextDim","Stroke","Accent","ToggleOn"}) do colors[k]={5,50,100} end
local stored={["Comunidad - Original"]={existing=true}}
local selected
local host={
 getCurrentTheme=function() return "Original",{Palette=colors,Background="123"} end,
 themeExists=function(n) return stored[n]~=nil end,
 installTheme=function(n,v) stored[n]=v;return true end,
 activateTheme=function(n) selected=n;return true end,
 removeTheme=function(n) stored[n]=nil end,
}
local function request(req)
 requests[#requests+1]=req
 if req.Url:find("raw.githubusercontent.com",1,true) then return {StatusCode=200,Body=png} end
 if req.Method=="POST" then records[#records+1]=current;return {StatusCode=201,Body="ok"} end
 return {StatusCode=200,Body="list"}
end
local root=Instance.new("Frame");root.Parent=Instance.new("Frame")
local window={CreateTab=function() return {Page=root} end}
window.LibrarySizeMode="Large";window.TabIconLayout="Carousel"
local slider=27
window._GlobalOptionRegistry={{Kind="Slider",Id="Move::Speed",GetValue=function()return slider end,SetValue=function(v)slider=v end,Min=0,Max=100}}
function window:SetLibraryVersion(v) self.LibrarySizeMode=v and "Large" or "Small" end
function window:SetTabIconLayout(v) self.TabIconLayout=v end
host.window=window
host.apiUrl="https://test"
host.request=request
host.makeThemeAdapter=makeTheme
host.makeImageResolver=makeImage
host.createTab=attach
host.makeConfigAdapter=makeConfig
attachBridge(host)
local function find(class,text)
 for _,o in ipairs(all) do if not o.dead and o.ClassName==class and (o.Text==text or o.PlaceholderText==text) then return o end end
end
find("TextBox","Nombre de la publicación").Text="Mi diseño"
find("TextBox","Imagen: ID de Roblox o enlace directo de GitHub").Text="https://raw.githubusercontent.com/u/r/main/art.png"
find("TextButton","Publicar").click()
assert(#records==1 and records[1].data.theme.Palette.Accent[2]==50)
local card=find("TextLabel","Mi diseño");assert(card)
local apply=find("TextButton","Aplicar");assert(apply and apply.click);apply.click()
assert(selected=="Comunidad - Original (2)")
assert(stored["Comunidad - Original"].existing and stored[selected].Palette.Accent[2]==50)
local found=false
for _,o in ipairs(all) do if not o.dead and o.ClassName=="ImageLabel" and type(o.Image)=="string" and o.Image:match("^asset:") then found=true end end
assert(found,"portada GitHub resuelta")
find("TextButton","Categoría: Temas").click()
local groupButton=assert(find("TextButton","Compartir ajustes: Todas las pestañas"));assert(groupButton.Visible)
groupButton.click();assert(groupButton.Text=="Compartir ajustes: Move")
find("TextBox","Nombre de la publicación").Text="Mi configuración"
find("TextButton","Publicar").click()
assert(records[2].data.kind=="stats" and records[2].data.sliders["Move::Speed"]==27)
slider=2
window.LibrarySizeMode="Small";window.TabIconLayout="Original"
local last
for _,o in ipairs(all) do if not o.dead and o.ClassName=="TextButton" and o.Text=="Aplicar" then last=o end end
assert(last);last.click()
assert(slider==27 and window.LibrarySizeMode=="Small" and window.TabIconLayout=="Original")
local c=makeConfig(window)
assert(not c.apply({version=1,size="Bad",iconLayout="Original"}))
print("OK: publicación y aplicación de temas y ajustes, portada GitHub (simulado)")
'''
lib=ctypes.CDLL("liblua5.4.so.0");lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
st=lib.luaL_newstate();lib.luaL_openlibs(st)
rc=lib.luaL_loadstring(st,test.encode())
if rc==0:rc=lib.lua_pcallk(st,0,0,0,0,None)
if rc:raise SystemExit(lib.lua_tolstring(st,-1,None).decode())
