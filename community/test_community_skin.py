import ctypes
from pathlib import Path
pre=Path("test_client.py").read_text().split("test=r'''",1)[1].split("'''",1)[0].split("local sent={}",1)[0]
src=Path("client.lua").read_text()
test=pre+"\nlocal attach=(function()\n"+src+"\nend)()\n"+r'''
local theme={Background="bg1",Secondary="surface1",Accent="accent1",AccentText="contrast1",Text="text1",TextDim="dim1",TabActive="tab1"}
local refresh,icons
icons={}
local http={JSONDecode=function()return {posts={}}end}
game={GetService=function(_,s)if s=="Players" then return {LocalPlayer={Name="U",UserId=1}}end return http end}
local page=Instance.new("Frame");page.Parent=Instance.new("Frame");page.Visible=true
attach({CreateTab=function()return {Page=page}end},{apiUrl="https://test",request=function()return {StatusCode=200,Body="ok"}end,
 getTheme=function()return theme end,bindThemeRefresh=function(f)refresh=f end,
 bindNavIcon=function(icon,en,es)icons[#icons+1]={icon,en,es}end})
local function find(cls,text)for _,o in ipairs(all)do if not o.dead and o.ClassName==cls and (o.Text==text or o.PlaceholderText==text)then return o end end end
local box=assert(find("TextBox","Nombre de la publicación"));local plus=assert(find("TextButton","+"));local bar
for _,o in ipairs(all)do if o.Name=="YinCommunityNavigation" then bar=o end end
assert(box.BackgroundColor3=="surface1" and plus.BackgroundColor3=="bg1" and bar.BackgroundColor3=="bg1")
assert(bar.BackgroundTransparency==1 and box.BackgroundTransparency==0.43)
local themes=assert(find("TextButton","Temas"));assert(themes.BackgroundTransparency==1)
themes.click();assert(themes.BackgroundTransparency==0 and themes.BackgroundColor3=="tab1")
assert(#icons==4 and icons[1][2]=="Themes" and icons[2][2]=="Settings")
local function child(parent,name)for _,o in ipairs(all) do if o.Parent==parent and o.Name==name then return o end end end
assert(child(themes,"ActiveMarker").Visible and child(themes,"YYActiveStroke").Enabled and child(themes,"YYActiveGrad").Enabled)
plus.click();assert(plus.BackgroundTransparency==0 and themes.BackgroundTransparency==1)
assert(child(plus,"ActiveMarker").Visible and not child(themes,"ActiveMarker").Visible)
local cancel=assert(find("TextButton","Volver al feed"));cancel.click()
assert(plus.BackgroundTransparency==1 and not child(plus,"YYActiveStroke").Enabled)
themes.click()
theme={Background="bg2",Secondary="surface2",Accent="accent2",AccentText="contrast2",Text="text2",TextDim="dim2",TabActive="tab2"};refresh()
assert(box.BackgroundColor3=="surface2" and box.TextColor3=="text2" and plus.BackgroundColor3=="bg2" and themes.BackgroundColor3=="tab2" and bar.BackgroundColor3=="bg2")
print("OK: superficies, texto y barra cambian con la paleta; cuatro iconos enlazados")
'''
lib=ctypes.CDLL("liblua5.4.so.0");lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
s=lib.luaL_newstate();lib.luaL_openlibs(s);rc=lib.luaL_loadstring(s,test.encode())
if rc==0:rc=lib.lua_pcallk(s,0,0,0,0,None)
if rc:raise SystemExit(lib.lua_tolstring(s,-1,None).decode())
