import ctypes
from pathlib import Path

source = Path("verified_theme_persist.lua").read_text()
test = "local make=(function()\n" + source + "\nend)()\n" + r'''
local files = {themes="original"}
local failWrite, failRead = false, false
local save = make({path="themes", snapshot=function() return "new" end,
 encode=function(value) return value end,
 exists=function(path) return files[path] ~= nil end,
 read=function(path) if failRead then error("read failed") end; return assert(files[path]) end,
 write=function(path,value) if failWrite and path=="themes" then files[path]="bad"; failWrite=false; error("write failed") end; files[path]=value end})
assert(save() and files.themes=="new" and files["themes.comunidad.bak"]=="original")
files.themes="old"
failWrite=true
assert(not save() and files.themes=="old" and files["themes.comunidad.bak"]=="old")
failRead=true
assert(not save() and files.themes=="old")
print("OK: guardado verificado, respaldo y recuperación simulados")
'''
lib=ctypes.CDLL("liblua5.4.so.0"); lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
state=lib.luaL_newstate();lib.luaL_openlibs(state)
rc=lib.luaL_loadstring(state,test.encode())
if rc==0: rc=lib.lua_pcallk(state,0,0,0,0,None)
if rc: raise SystemExit(lib.lua_tolstring(state,-1,None).decode())
