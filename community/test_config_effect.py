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
print("OK: efectos, publicaciones anteriores y reversión de configuración")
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
