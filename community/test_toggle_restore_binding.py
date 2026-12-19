import ctypes
from pathlib import Path

pre=Path("test_client.py").read_text().split("test=r'''",1)[1].split("'''",1)[0].split("local sent={}",1)[0]
module_path=Path("../src/modules/43_Community.lua")
if not module_path.exists(): module_path=Path("repo/src/modules/43_Community.lua")
module=module_path.read_text()
test=pre+r'''
local disk,tokens,serial,posted,posts={}, {},0,nil,{}
local deferred={}
task.defer=function(f)deferred[#deferred+1]=f end
local function drain()while #deferred>0 do local f=table.remove(deferred,1);f()end end
function isfile(p)return disk[p]~=nil end
function readfile(p)return assert(disk[p]) end
function writefile(p,v)disk[p]=v end
function warn(s)error(s)end
local function copy(x)if type(x)~="table" then return x end local o={} for k,v in pairs(x)do o[k]=copy(v)end return o end
local HttpService={JSONEncode=function(_,obj)serial=serial+1;local key="data"..serial;tokens[key]=copy(obj);posted=copy(obj);return key end,
 JSONDecode=function(_,s)if s=="list" then return {posts=copy(posts)} end return copy(assert(tokens[s]))end}
game={GetService=function(_,s)if s=="Players" then return {LocalPlayer={Name="U",UserId=1}} end return HttpService end}
local controls,removers={},{}
local function open()
 local CustomThemes,CustomThemeOrder,ThemePalettes={},{},{}
 local ThemeBackgroundImages,ThemeBackgroundVideos,ThemeClickSounds,ThemeTabIcons={},{},{},{}
 local CUSTOM_THEMES_FILE="themes"
 local function colorToArray(x)return x end
 local function applyCustomThemeToRuntime()return true end
 local FloatingPillV5={Studio={File="float",Data={Global={},Overrides={}},Sanitize=function(d)return d end,Copy=copy,ApplyAll=function()end}}
 local Window={CurrentTheme="Senju",ScreenGui={Parent=true},_GlobalOptionRegistry={}}
 function Window._RegisterGlobalOption(tab,data)data.Tab=tab;table.insert(Window._GlobalOptionRegistry,data)end
 local page=Instance.new("Frame");page.Parent=Instance.new("Frame")
 local tab={Page=page}
 function tab:CreateFloatingToggle(es,en,state,cb)local c={title=es,callback=cb,Holder=Instance.new("Frame")};controls[#controls+1]=c;return c end
 function tab:CreateButton(es,en,cb)local b=Instance.new("Frame");b.Parent=page;removers[#removers+1]=cb;return b end
 function Window:CreateTab()return tab end
 local function req(r)if r.Method=="POST" then return {StatusCode=201,Body="ok"} end return {StatusCode=200,Body="list"}end
 local options={Comunidad={apiUrl="https://test",request=req}}
''' + module + r'''
 return Window,page
end
local function register(window)
 local tab={};window._RegisterGlobalOption(tab,{Id="Move::Jump",NameSpanish="Jump",Kind="Toggle",GetValue=function()return false end,SetValue=function()end})
 drain()
end
local win,page=open();register(win)
local function find(class,text)
 for _,o in ipairs(all)do if not o.dead and o.ClassName==class and (o.Text==text or o.PlaceholderText==text)then return o end end
end
posts={{title="Salto",category="toggle",data={kind="toggle",version=1,design={},action={type="builtin",id="Move::Jump"}}}}
find("TextButton","Categoría: Temas").click();find("TextButton","Categoría: Configuraciones").click()
local apply
for i=#all,1,-1 do local o=all[i];if not o.dead and o.ClassName=="TextButton" and o.Text=="Aplicar" then apply=o;break end end
assert(apply);apply.click();assert(#controls==1 and isfile("yin_yang_community_toggles.json"),"se instaló y guardó")
controls={};removers={};local win2=open();assert(#controls==0,"aún falta registrar la función")
register(win2);assert(#controls==1 and controls[1].title=="Salto")
drain();assert(#controls==1,"sin duplicados")
assert(#removers==1);removers[1]()
controls={};local win3=open();register(win3);assert(#controls==0,"quitar al reiniciar")
print("OK: integración reconstruye al registrar la función y permite quitar al reiniciar")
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
