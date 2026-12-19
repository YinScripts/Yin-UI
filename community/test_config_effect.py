import ctypes
from pathlib import Path

source=Path("config_adapter.lua").read_text()
test="local make=(function()\n"+source+"\nend)()\n"+r'''
local win={LibrarySizeMode="Small",TabIconLayout="Original",CurrentTextEffect="Rainbow"}
function win:SetLibraryVersion(v) self.LibrarySizeMode=v and "Large" or "Small" end
function win:SetTabIconLayout(v) self.TabIconLayout=v end
function win:SetTextEffect(v) if v=="FireEffect" then error("fallo") end self.CurrentTextEffect=v end
local adapter=make(win)
local saved=assert(adapter.capture());assert(saved.effect=="Rainbow")
assert(adapter.apply({version=1,size="Large",iconLayout="Carousel",effect="Ocean"}))
assert(win.LibrarySizeMode=="Large" and win.TabIconLayout=="Carousel" and win.CurrentTextEffect=="Ocean")
assert(adapter.apply({version=1,size="Small",iconLayout="Original"}))
assert(win.CurrentTextEffect=="Ocean", "publicaciones anteriores conservan efecto")
assert(not adapter.apply({version=1,size="Large",iconLayout="Carousel",effect="not_valid"}))
assert(not adapter.apply({version=1,size="Large",iconLayout="Carousel",effect="FireEffect"}))
assert(win.LibrarySizeMode=="Small" and win.TabIconLayout=="Original" and win.CurrentTextEffect=="Ocean")
local one,two,third=12,22,7
win._GlobalOptionRegistry={
 {Kind="Slider",Id="Move::Speed",GetValue=function()return one end,SetValue=function(v)one=v end,Min=0,Max=30},
 {Kind="Slider",Id="Move::Speed",GetValue=function()return two end,SetValue=function(v)two=v end,Min=0,Max=40},
 {Kind="Slider",Id="Extra::Size",GetValue=function()return third end,SetValue=function(v)third=v end,Min=0,Max=10},
 {Kind="Toggle",Id="Move::Private",GetValue=function()return true end,SetValue=function()end}}
local groups=adapter.groups();assert(#groups==2 and groups[1]=="Move" and groups[2]=="Extra")
local stats=assert(adapter.capture({stats=true,group="Move"}))
assert(stats.kind=="stats" and stats.sliders["Move::Speed"]==12 and stats.sliders["Move::Speed#2"]==22 and stats.sliders["Extra::Size"]==nil)
one=0;two=0;assert(adapter.apply(stats));assert(one==12 and two==22 and third==7)
local ok,msg=adapter.apply({kind="stats",version=1,sliders={["Move::Speed"]=999,["Missing::Speed"]=10}})
assert(ok and one==30 and msg:find("omitido",1,true))
assert(not adapter.apply({kind="stats",version=1,sliders={["Other::X"]=10}}))
assert(not adapter.capture({stats=true,group="Inexistente"}))
print("OK: estadísticas por pestaña, duplicados, límites y compatibilidad anterior")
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
