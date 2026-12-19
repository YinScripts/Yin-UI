import ctypes
from pathlib import Path

source_path=Path("../src/template/016.txt")
if not source_path.exists(): source_path=Path("repo/src/template/016.txt")
source=source_path.read_text()
start=source.index("    function YinIcons.apply(image, name, allowed)")
end=source.index("    function YinIcons.applyControl",start)
test=r'''
local Theme={ThemeName="Dark"}
local ThemeTabIcons={}
local Color3={new=function(r,g,b)return {r,g,b}end}
local callbacks={}
local YinIcons={}
function YinIcons.get(name,fn) callbacks[#callbacks+1]={name=name,fn=fn} end
''' + source[start:end] + r'''
local image={Parent=true,Image="fallback"}
YinIcons.applyTab(image,"Community","Comunidad")
assert(callbacks[1].name=="community");callbacks[1].fn("normal-asset");assert(image.Image=="normal-asset")
Theme.ThemeName="Navidad"
YinIcons.applyTab(image,"Community","Comunidad")
assert(callbacks[2].name=="community_navidad");callbacks[2].fn("xmas-asset");assert(image.Image=="xmas-asset")
YinIcons.applyTab(image,"Community","Comunidad")
Theme.ThemeName="Dark";callbacks[3].fn("stale-xmas");assert(image.Image=="xmas-asset")
YinIcons.applyTab(image,"Community","Comunidad");callbacks[4].fn("normal-again");assert(image.Image=="normal-again")
Theme.ThemeName="Navidad";ThemeTabIcons.Navidad={Community="themed"}
local n=#callbacks;YinIcons.applyTab(image,"Community","Comunidad");assert(#callbacks==n,"respeta icono del tema personalizado")
print("OK: selección normal/navideña, cambios rápidos y prioridad de tema")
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
