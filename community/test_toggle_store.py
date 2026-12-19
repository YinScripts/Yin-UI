import ctypes
from pathlib import Path

source=Path("toggle_store.lua").read_text()
test="local make=(function()\n"+source+"\nend)()\n"+r'''
local disk,available,creations,allowSave={},false,0,true
local host={
 load=function()return true,disk end,
 save=function(items) if not allowSave then return false end;disk={} for i,v in ipairs(items)do disk[i]={id=v.id,title=v.title}end return true end,
 create=function(id,title) if not available then return false end;creations=creations+1;return true end,
}
local store=make(host)
assert(not store.install("Move::Jump","Salto") and #disk==0)
available=true
assert(store.install("Move::Jump","Salto") and #disk==1 and creations==1)
assert(store.install("Move::Jump","Salto") and #disk==1 and creations==1)
assert(not store.install("Move::Run","Salto") and #disk==1,"no reutilizar nombres")
local restored=make(host);available=false;restored.restore();assert(creations==1)
available=true;restored.restore();restored.restore();assert(creations==2)
allowSave=false;assert(not restored.forget("Move::Jump","Salto") and #disk==1)
allowSave=true;assert(restored.forget("Move::Jump","Salto") and #disk==0)
local bad=make({load=function()return true,{unexpected="do not overwrite"}end,save=function()error("unsafe")end,create=function()return true end})
assert(not bad.install("id","Nombre"))
assert(not store.install("bad\nid","Nombre"))
print("OK: persistencia, restauración tardía, duplicados, eliminación y datos corruptos")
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
