import ctypes
from pathlib import Path

source=Path("toggle_adapter.lua").read_text()
test="local make=(function()\n"+source+"\nend)()\n"+r'''
local calls=0
local adapter=make({
 sanitizeDesign=function(d) assert(type(d)=="table");return {Shape=d.Shape} end,
 captureDesign=function()return {Shape="Round",ignored="x"}end,
 hasBuiltin=function(id)return id=="Move::Jump"end,
 applyDesign=function(d,a) calls=calls+1;return d.Shape=="Round" end,
})
local visual=assert(adapter.capture({type="visual"}));assert(visual.design.ignored==nil)
assert(adapter.apply(visual) and calls==1)
local builtin=assert(adapter.capture({type="builtin",id="Move::Jump"}))
assert(adapter.apply(builtin) and calls==2)
builtin.action.id="Missing";assert(not adapter.apply(builtin) and calls==2)
local code=assert(adapter.capture({type="code",code="return 42"}))
assert(adapter.inspect(code).action.code=="return 42")
assert(not adapter.apply(code) and calls==2,"el código no debe ejecutarse")
assert(not adapter.capture({type="code",code=string.rep("a",8001)}))
assert(not adapter.capture({type="builtin",id="bad\nid"}))
print("OK: diseños, funciones existentes y código como datos; sin ejecución automática")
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
