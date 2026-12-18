import ctypes
from pathlib import Path
source=Path("yinui_theme_hooks.lua").read_text()
adapter=Path("theme_adapter.lua").read_text()
test="local makeHooks=(function()\n"+source+"\nend)()\nlocal makeAdapter=(function()\n"+adapter+"\nend)()\n"+r'''
local keys={"Background","Secondary","AccentOff","Text","TextDim","Stroke","Accent","ToggleOn"}
local original={}
for _,k in ipairs(keys) do original[k]={1,2,3} end
local custom,order,palettes={}, {}, {Senju=original}
local current,allowSave,refreshes="Senju",true,0
local runtime={
 customThemes=custom,customOrder=order,palettes=palettes,backgrounds={Senju="123"},
 videos={Senju={Id="456",Looped=false,Volume=0.5}},sounds={Senju="789"},icons={Senju={Inicio="222"}},
 currentName=function() return current end,
 paletteToArray=function(c) return {c[1],c[2],c[3]} end,
 applyRuntime=function(name,data) palettes[name]=data.Palette;return true end,
 clearRuntime=function(name) palettes[name]=nil end,
 persist=function() return allowSave end,
 setTheme=function(name) current=name;return true end,
 refresh=function() refreshes=refreshes+1 end,
}
local host=makeHooks(runtime)
local adapter=makeAdapter(host)
local data=assert(adapter.capture("theme"))
assert(data.name=="Senju" and data.theme.Background=="123")
assert(data.theme.Video=="456" and data.theme.VideoLooped==false and data.theme.VideoVolume==0.5)
assert(data.theme.Sound=="789" and data.theme.TabIcons.Inicio=="222")
local ok,name=adapter.apply("theme",data)
assert(ok and current==name and custom[name] and palettes[name])
assert(#order==1 and refreshes==1)
local first=custom[name]
local ok2,name2=adapter.apply("theme",data)
assert(ok2 and name2~=name and custom[name]==first and #order==2)
allowSave=false
local failed=adapter.apply("theme",data)
assert(failed==false and #order==2 and custom["Comunidad - Senju (3)"]==nil)
assert(not host.removeTheme(name))
assert(custom[name]==first and #order==2, "failed deletion must restore in-memory state")
allowSave=true
assert(host.removeTheme(name) and custom[name]==nil and #order==1)
print("OK: Yin-UI oficial, instalación, colisiones y errores de persistencia")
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
