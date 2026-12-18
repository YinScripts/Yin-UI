import ctypes
from pathlib import Path
source=Path("theme_adapter.lua").read_text()
test="local make = (function()\n"+source+"\nend)()\n"+r'''
local palette={}
for _,key in ipairs({"Background","Secondary","AccentOff","Text","TextDim","Stroke","Accent","ToggleOn"}) do palette[key]={0,100,255} end
local original={Palette=palette,Background="123",Sound="",TabIcons={Home="rbxassetid://42"}}
local themes={["Comunidad - Mi tema"]={original=true}}
local active
local host={
 getCurrentTheme=function() return "Mi tema",original end,
 themeExists=function(n) return themes[n]~=nil end,
 installTheme=function(n,v) themes[n]=v; return true end,
 activateTheme=function(n) active=n; return true end,
 removeTheme=function(n) themes[n]=nil end,
}
local a=make(host)
local data=a.capture("theme")
assert(data and data.version==1 and data.theme.Palette.Text[2]==100)
data.theme.Palette.Text[2]=101
assert(original.Palette.Text[2]==100, "la copia no debe mutar el original")
local ok,name=a.apply("theme",data)
assert(ok and name=="Comunidad - Mi tema (2)" and active==name)
assert(themes["Comunidad - Mi tema"].original, "no sobrescribir")
data.theme.Palette.Text[1]=0/0
assert(a.apply("theme",data)==false)
data.theme.Palette.Text[1]=0
data.theme.Background="https://bad.example/x.png"
assert(a.apply("theme",data)==false)
data.theme.Background="https://raw.githubusercontent.com/u/r/main/background.png"
assert(a.apply("theme",data)==false, "los fondos GitHub todavía no se convierten al aplicar")
data.theme.Background="123"
host.activateTheme=function() return false end
local result=a.apply("theme",data)
assert(result==false and themes["Comunidad - Mi tema (3)"]==nil, "revertir fallo")
assert(a.capture("config")==nil)
print("OK: exportación, validación, copia, colisiones y reversión")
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
