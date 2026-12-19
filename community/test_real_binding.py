import ctypes
from pathlib import Path

pre = Path("test_client.py").read_text().split("test=r'''", 1)[1].split("'''", 1)[0].split("local sent={}", 1)[0]
module_path = Path("../src/modules/43_Community.lua")
if not module_path.exists(): module_path = Path("repo/src/modules/43_Community.lua")
module = module_path.read_text()
test = pre + r'''
local records,current,disk = {},nil,{}
local httpService = {
 JSONEncode=function(_,value) current=value; return "encoded" end,
 JSONDecode=function(_,text) if text=="list" then return {posts=records} end;return {} end,
}
game={GetService=function(_,service)
 if service=="Players" then return {LocalPlayer={Name="User", UserId=123}} end
 if service=="HttpService" then return httpService end
end}
function isfile(path) return disk[path]~=nil end
function readfile(path) return assert(disk[path]) end
function writefile(path,value) disk[path]=value end
function warn(x) error(x) end
local HttpService=httpService
local YinIcons={applyTab=function()end}
local CustomThemes,CustomThemeOrder={},{}
local keys={"Background","Secondary","AccentOff","Text","TextDim","Stroke","Accent","ToggleOn"}
local colors={} for _,key in ipairs(keys) do colors[key]={5,50,100} end
local ThemePalettes={Senju=colors}
local ThemeBackgroundImages,ThemeBackgroundVideos,ThemeClickSounds,ThemeTabIcons={},{},{},{}
local FloatingPillV5={Studio={File="float",Data={Global={},Overrides={}},Sanitize=function(d)return d end,
 Copy=function(d)local t={} for k,v in pairs(d) do t[k]=v end return t end,ApplyAll=function()end}}
local CUSTOM_THEMES_FILE="themes"
local function colorToArray(value) return {value[1],value[2],value[3]} end
local function applyCustomThemeToRuntime(name,data) ThemePalettes[name]=data.Palette;return true end
local page=Instance.new("Frame"); page.Parent=Instance.new("Frame")
local Window={CurrentTheme="Senju",LibrarySizeMode="Small",TabIconLayout="Original"}
function Window:CreateTab() return {Page=page} end
function Window:SetTheme(name) assert(ThemePalettes[name]);self.CurrentTheme=name end
function Window:SetLibraryVersion(value) self.LibrarySizeMode=value and "Large" or "Small" end
function Window:SetTabIconLayout(value) self.TabIconLayout=value end
local refreshed=0
function Window._RefreshCommunityThemes() refreshed=refreshed+1 end
local function req(r)
 if r.Method=="POST" then records[#records+1]=current; return {StatusCode=201,Body="ok"} end
 return {StatusCode=200,Body="list"}
end
local options={Comunidad={apiUrl="https://test",request=req}}
''' + "\n" + module + r'''
assert(Window.CommunityTab)
local function find(class,text)
 for _,o in ipairs(all) do if not o.dead and o.ClassName==class and (o.Text==text or o.PlaceholderText==text) then return o end end
end
find("TextBox","Nombre de la publicación").Text="Tema de prueba"
find("TextButton","Publicar").click()
assert(#records==1 and records[1].data.theme.Palette.Accent[2]==50)
find("TextButton","Aplicar").click()
assert(Window.CurrentTheme=="Comunidad - Senju")
assert(CustomThemes[Window.CurrentTheme] and #CustomThemeOrder==1 and disk.themes and refreshed==1)
print("OK: integración optativa con registros y guardado de Yin-UI simulados")
'''
lib=ctypes.CDLL("liblua5.4.so.0");lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
state=lib.luaL_newstate();lib.luaL_openlibs(state)
rc=lib.luaL_loadstring(state,test.encode())
if rc==0: rc=lib.lua_pcallk(state,0,0,0,0,None)
if rc: raise SystemExit(lib.lua_tolstring(state,-1,None).decode())
